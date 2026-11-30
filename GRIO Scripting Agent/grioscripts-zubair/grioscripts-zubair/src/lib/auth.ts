import crypto from 'crypto';
import { headers } from 'next/headers';
import { prisma } from '@/lib/prisma';

export interface AuthenticatedUser {
  id: string;
  email: string | null;
  name: string | null;
  image: string | null;
}

export type OAuthProvider = 'google' | 'github';

const SESSION_DURATION_MS = 1000 * 60 * 60 * 24 * 30; // 30 days

function getAuthSecret(): string {
  return process.env.AUTH_SECRET || process.env.NEXTAUTH_SECRET || 'grio-dev-auth-secret-change-in-production';
}

export function extractBearerTokenFromHeaders(): string | null {
  try {
    const hdrs = headers();
    const authHeader = hdrs.get('authorization') || hdrs.get('Authorization');
    if (!authHeader) return null;
    const match = authHeader.match(/^Bearer\s+(.+)$/i);
    return match ? match[1].trim() : null;
  } catch {
    return null;
  }
}

/**
 * Resolves the authenticated user session for API handlers.
 * 1. If `Authorization: Bearer <sessionToken>` is present, validates the Prisma Session.
 * 2. Otherwise, falls back to the deterministic development user (`dev-user-001`).
 */
export async function getAuthenticatedUser(): Promise<AuthenticatedUser> {
  const bearerToken = extractBearerTokenFromHeaders();

  if (bearerToken && !bearerToken.startsWith('dev-session-')) {
    const session = await prisma.session.findUnique({
      where: { sessionToken: bearerToken },
      include: { user: true },
    });

    if (!session || session.expires.getTime() <= Date.now()) {
      throw new Error('Invalid or expired session token');
    }

    return {
      id: session.user.id,
      email: session.user.email,
      name: session.user.name,
      image: session.user.image,
    };
  }

  const devUserId = process.env.DEV_USER_ID || 'dev-user-001';
  const devUserEmail = process.env.DEV_USER_EMAIL || 'dev@grio.local';
  const devUserName = process.env.DEV_USER_NAME || 'Developer User';

  const user = await prisma.user.upsert({
    where: { id: devUserId },
    update: {},
    create: {
      id: devUserId,
      email: devUserEmail,
      name: devUserName,
    },
  });

  return {
    id: user.id,
    email: user.email,
    name: user.name,
    image: user.image,
  };
}

/**
 * Convenience helper returning the authenticated user's ID.
 */
export async function getAuthenticatedUserId(): Promise<string> {
  const user = await getAuthenticatedUser();
  return user.id;
}

export interface SignedOAuthState {
  provider: OAuthProvider;
  redirectUri: string;
  exp: number;
  nonce: string;
}

export function signOAuthState(payload: Omit<SignedOAuthState, 'exp' | 'nonce'>): string {
  const data: SignedOAuthState = {
    ...payload,
    exp: Date.now() + 1000 * 60 * 10, // 10 minutes
    nonce: crypto.randomBytes(12).toString('hex'),
  };
  const encoded = Buffer.from(JSON.stringify(data), 'utf8').toString('base64url');
  const sig = crypto
    .createHmac('sha256', getAuthSecret())
    .update(encoded)
    .digest('base64url');
  return `${encoded}.${sig}`;
}

export function verifyOAuthState(stateToken: string): SignedOAuthState | null {
  const parts = stateToken.split('.');
  if (parts.length !== 2) return null;
  const [encoded, sig] = parts;
  const expectedSig = crypto
    .createHmac('sha256', getAuthSecret())
    .update(encoded)
    .digest('base64url');

  const sigBuf = Buffer.from(sig);
  const expectedBuf = Buffer.from(expectedSig);
  if (sigBuf.length !== expectedBuf.length || !crypto.timingSafeEqual(sigBuf, expectedBuf)) {
    return null;
  }

  try {
    const parsed = JSON.parse(Buffer.from(encoded, 'base64url').toString('utf8')) as SignedOAuthState;
    if (!parsed.exp || parsed.exp < Date.now()) return null;
    if (parsed.provider !== 'google' && parsed.provider !== 'github') return null;
    return parsed;
  } catch {
    return null;
  }
}

export function getRequestOrigin(req: Request): string {
  const url = new URL(req.url);
  const forwardedProto = req.headers.get('x-forwarded-proto');
  const forwardedHost = req.headers.get('x-forwarded-host');
  if (forwardedHost) {
    const proto = forwardedProto || url.protocol.replace(':', '') || 'https';
    return `${proto}://${forwardedHost}`;
  }
  return url.origin;
}

export function isAllowedMobileRedirectUri(uri: string): boolean {
  return uri.startsWith('grio://auth/callback');
}

export async function createMobileSession(params: {
  provider: OAuthProvider;
  providerAccountId: string;
  email: string | null;
  name: string | null;
  image: string | null;
  accessToken?: string;
  refreshToken?: string;
  expiresAt?: number;
  tokenType?: string;
  scope?: string;
  idToken?: string;
}) {
  const existingAccount = await prisma.account.findUnique({
    where: {
      provider_providerAccountId: {
        provider: params.provider,
        providerAccountId: params.providerAccountId,
      },
    },
    include: { user: true },
  });

  let user = existingAccount?.user ?? null;

  if (!user && params.email) {
    user = await prisma.user.findUnique({
      where: { email: params.email },
    });
  }

  if (!user) {
    user = await prisma.user.create({
      data: {
        email: params.email,
        name: params.name,
        image: params.image,
      },
    });
  } else {
    user = await prisma.user.update({
      where: { id: user.id },
      data: {
        name: user.name ?? params.name,
        image: params.image ?? user.image,
      },
    });
  }

  await prisma.account.upsert({
    where: {
      provider_providerAccountId: {
        provider: params.provider,
        providerAccountId: params.providerAccountId,
      },
    },
    update: {
      userId: user.id,
      access_token: params.accessToken,
      refresh_token: params.refreshToken,
      expires_at: params.expiresAt,
      token_type: params.tokenType,
      scope: params.scope,
      id_token: params.idToken,
    },
    create: {
      userId: user.id,
      type: 'oauth',
      provider: params.provider,
      providerAccountId: params.providerAccountId,
      access_token: params.accessToken,
      refresh_token: params.refreshToken,
      expires_at: params.expiresAt,
      token_type: params.tokenType,
      scope: params.scope,
      id_token: params.idToken,
    },
  });

  const sessionToken = crypto.randomUUID();
  const expires = new Date(Date.now() + SESSION_DURATION_MS);

  await prisma.session.create({
    data: {
      sessionToken,
      userId: user.id,
      expires,
    },
  });

  return { user, sessionToken, expires };
}
