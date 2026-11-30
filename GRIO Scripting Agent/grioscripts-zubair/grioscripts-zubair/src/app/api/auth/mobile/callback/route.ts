import { NextRequest, NextResponse } from 'next/server';
import {
  createMobileSession,
  getRequestOrigin,
  isAllowedMobileRedirectUri,
  OAuthProvider,
  verifyOAuthState,
} from '@/lib/auth';

export const dynamic = 'force-dynamic';

function renderReturnToAppHtml(targetUrl: string, title: string, description: string): NextResponse {
  const html = `<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>${title}</title>
  <style>
    body { background:#121212; color:#F5F5F7; font-family:Inter,system-ui,sans-serif; padding:24px; display:flex; align-items:center; justify-content:center; min-height:100vh; margin:0; }
    .card { max-width:420px; width:100%; background:#1C1C1C; border:1px solid #303031; border-radius:14px; padding:24px; text-align:center; }
    h1 { font-size:18px; margin:0 0 8px; }
    p { font-size:13px; color:#86868B; line-height:1.5; margin:0 0 18px; }
    a { display:inline-block; background:#1D8CD8; color:#fff; text-decoration:none; padding:11px 18px; border-radius:10px; font-weight:600; font-size:13px; }
  </style>
</head>
<body>
  <div class="card">
    <h1>${title}</h1>
    <p>${description}</p>
    <a href="${targetUrl.replace(/"/g, '&quot;')}">Open GRIO App</a>
  </div>
  <script>window.location.href = ${JSON.stringify(targetUrl)};</script>
</body>
</html>`;

  return new NextResponse(html, {
    status: 200,
    headers: { 'Content-Type': 'text/html; charset=utf-8' },
  });
}

async function exchangeGoogleCode(code: string, callbackUrl: string) {
  const clientId = process.env.GOOGLE_CLIENT_ID?.trim() || '';
  const clientSecret = process.env.GOOGLE_CLIENT_SECRET?.trim() || '';

  const tokenRes = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      code,
      client_id: clientId,
      client_secret: clientSecret,
      redirect_uri: callbackUrl,
      grant_type: 'authorization_code',
    }),
  });

  if (!tokenRes.ok) {
    const errText = await tokenRes.text();
    throw new Error(`Google token exchange failed (${tokenRes.status}): ${errText}`);
  }

  const tokenData = (await tokenRes.json()) as {
    access_token?: string;
    refresh_token?: string;
    expires_in?: number;
    token_type?: string;
    scope?: string;
    id_token?: string;
  };

  if (!tokenData.access_token) {
    throw new Error('Google did not return an access token.');
  }

  const profileRes = await fetch('https://www.googleapis.com/oauth2/v3/userinfo', {
    headers: { Authorization: `Bearer ${tokenData.access_token}` },
  });

  if (!profileRes.ok) {
    throw new Error(`Failed to fetch Google user profile (${profileRes.status})`);
  }

  const profile = (await profileRes.json()) as {
    sub: string;
    email?: string;
    name?: string;
    picture?: string;
  };

  return {
    providerAccountId: String(profile.sub),
    email: profile.email ?? null,
    name: profile.name ?? null,
    image: profile.picture ?? null,
    accessToken: tokenData.access_token,
    refreshToken: tokenData.refresh_token,
    expiresAt: tokenData.expires_in
      ? Math.floor(Date.now() / 1000) + tokenData.expires_in
      : undefined,
    tokenType: tokenData.token_type,
    scope: tokenData.scope,
    idToken: tokenData.id_token,
  };
}

async function exchangeGitHubCode(code: string, callbackUrl: string) {
  const clientId = process.env.GITHUB_CLIENT_ID?.trim() || '';
  const clientSecret = process.env.GITHUB_CLIENT_SECRET?.trim() || '';

  const tokenRes = await fetch('https://github.com/login/oauth/access_token', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Accept: 'application/json',
    },
    body: JSON.stringify({
      client_id: clientId,
      client_secret: clientSecret,
      code,
      redirect_uri: callbackUrl,
    }),
  });

  if (!tokenRes.ok) {
    const errText = await tokenRes.text();
    throw new Error(`GitHub token exchange failed (${tokenRes.status}): ${errText}`);
  }

  const tokenData = (await tokenRes.json()) as {
    access_token?: string;
    token_type?: string;
    scope?: string;
    error?: string;
    error_description?: string;
  };

  if (!tokenData.access_token) {
    throw new Error(tokenData.error_description || tokenData.error || 'GitHub did not return an access token.');
  }

  const ghHeaders = {
    Authorization: `Bearer ${tokenData.access_token}`,
    Accept: 'application/vnd.github+json',
    'User-Agent': 'GRIO-App',
  };

  const userRes = await fetch('https://api.github.com/user', { headers: ghHeaders });
  if (!userRes.ok) {
    throw new Error(`Failed to fetch GitHub user profile (${userRes.status})`);
  }

  const profile = (await userRes.json()) as {
    id: number;
    login?: string;
    name?: string | null;
    email?: string | null;
    avatar_url?: string | null;
  };

  let email = profile.email ?? null;
  if (!email) {
    const emailsRes = await fetch('https://api.github.com/user/emails', { headers: ghHeaders });
    if (emailsRes.ok) {
      const emails = (await emailsRes.json()) as Array<{
        email: string;
        primary: boolean;
        verified: boolean;
      }>;
      const primary = emails.find((e) => e.primary && e.verified) || emails.find((e) => e.verified) || emails[0];
      email = primary?.email ?? null;
    }
  }

  return {
    providerAccountId: String(profile.id),
    email,
    name: profile.name || profile.login || 'GitHub User',
    image: profile.avatar_url ?? null,
    accessToken: tokenData.access_token,
    tokenType: tokenData.token_type,
    scope: tokenData.scope,
  };
}

export async function GET(req: NextRequest) {
  const { searchParams } = new URL(req.url);
  const code = searchParams.get('code');
  const stateParam = searchParams.get('state');
  const oauthError = searchParams.get('error');
  const oauthErrorDesc = searchParams.get('error_description');
  const providerQuery = (searchParams.get('provider') || '').toLowerCase();

  const verifiedState = stateParam ? verifyOAuthState(stateParam) : null;
  const redirectUri =
    verifiedState && isAllowedMobileRedirectUri(verifiedState.redirectUri)
      ? verifiedState.redirectUri
      : 'grio://auth/callback';
  const provider: OAuthProvider =
    verifiedState?.provider ?? (providerQuery === 'github' ? 'github' : 'google');

  if (oauthError) {
    const errUrl = new URL(redirectUri);
    errUrl.searchParams.set('error', oauthError);
    errUrl.searchParams.set('provider', provider);
    errUrl.searchParams.set('message', oauthErrorDesc || `OAuth cancelled or denied (${oauthError}).`);
    return renderReturnToAppHtml(
      errUrl.toString(),
      'Authentication Cancelled',
      'Returning you to the GRIO app...'
    );
  }

  if (!verifiedState || !code) {
    const errUrl = new URL(redirectUri);
    errUrl.searchParams.set('error', 'invalid_oauth_state');
    errUrl.searchParams.set('provider', provider);
    errUrl.searchParams.set('message', 'Missing or expired OAuth state/code. Please try signing in again.');
    return renderReturnToAppHtml(
      errUrl.toString(),
      'Invalid OAuth Callback',
      'Returning you to the GRIO app...'
    );
  }

  try {
    const origin = getRequestOrigin(req);
    const callbackUrl = `${origin}/api/auth/mobile/callback?provider=${provider}`;

    const accountInfo =
      provider === 'google'
        ? await exchangeGoogleCode(code, callbackUrl)
        : await exchangeGitHubCode(code, callbackUrl);

    const { user, sessionToken } = await createMobileSession({
      provider,
      ...accountInfo,
    });

    const successUrl = new URL(redirectUri);
    successUrl.searchParams.set('token', sessionToken);
    successUrl.searchParams.set('userId', user.id);
    successUrl.searchParams.set('provider', provider);
    if (user.name) successUrl.searchParams.set('name', user.name);
    if (user.email) successUrl.searchParams.set('email', user.email);
    if (user.image) successUrl.searchParams.set('image', user.image);

    return renderReturnToAppHtml(
      successUrl.toString(),
      'Signed in to GRIO',
      `Authenticated with ${provider === 'google' ? 'Google' : 'GitHub'}. Returning to GRIO...`
    );
  } catch (err) {
    const message = err instanceof Error ? err.message : 'OAuth exchange failed.';
    const errUrl = new URL(redirectUri);
    errUrl.searchParams.set('error', 'oauth_exchange_failed');
    errUrl.searchParams.set('provider', provider);
    errUrl.searchParams.set('message', message);

    return renderReturnToAppHtml(
      errUrl.toString(),
      'OAuth Sign-In Error',
      message
    );
  }
}
