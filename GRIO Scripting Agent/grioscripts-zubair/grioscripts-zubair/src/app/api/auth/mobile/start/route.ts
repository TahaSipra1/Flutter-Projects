import { NextRequest, NextResponse } from 'next/server';
import {
  getRequestOrigin,
  isAllowedMobileRedirectUri,
  OAuthProvider,
  signOAuthState,
} from '@/lib/auth';

export const dynamic = 'force-dynamic';

function buildMobileErrorRedirect(
  redirectUri: string,
  provider: string,
  errorCode: string,
  message: string
): NextResponse {
  const target = new URL(redirectUri);
  target.searchParams.set('error', errorCode);
  target.searchParams.set('provider', provider);
  target.searchParams.set('message', message);

  const safeHref = target.toString();
  const html = `<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>GRIO OAuth Configuration</title>
  <style>
    body { background:#121212; color:#F5F5F7; font-family:Inter,system-ui,sans-serif; padding:24px; display:flex; align-items:center; justify-content:center; min-height:100vh; margin:0; }
    .card { max-width:440px; background:#1C1C1C; border:1px solid #303031; border-radius:14px; padding:24px; }
    h1 { font-size:18px; margin:0 0 8px; }
    p { font-size:13px; color:#86868B; line-height:1.5; margin:0 0 18px; }
    a { display:inline-block; background:#1D8CD8; color:#fff; text-decoration:none; padding:10px 16px; border-radius:10px; font-weight:600; font-size:13px; }
  </style>
</head>
<body>
  <div class="card">
    <h1>OAuth Setup Needed</h1>
    <p>${message.replace(/</g, '&lt;').replace(/>/g, '&gt;')}</p>
    <a href="${safeHref.replace(/"/g, '&quot;')}">Return to GRIO App</a>
  </div>
  <script>setTimeout(function(){ window.location.href = ${JSON.stringify(safeHref)}; }, 150);</script>
</body>
</html>`;

  return new NextResponse(html, {
    status: 200,
    headers: { 'Content-Type': 'text/html; charset=utf-8' },
  });
}

export async function GET(req: NextRequest) {
  const { searchParams } = new URL(req.url);
  const rawProvider = (searchParams.get('provider') || '').toLowerCase();
  const redirectUri = searchParams.get('redirect_uri') || 'grio://auth/callback';

  if (rawProvider !== 'google' && rawProvider !== 'github') {
    return NextResponse.json(
      { error: { code: 'bad_request', message: 'Unsupported OAuth provider. Use google or github.' } },
      { status: 400 }
    );
  }

  if (!isAllowedMobileRedirectUri(redirectUri)) {
    return NextResponse.json(
      { error: { code: 'bad_request', message: 'Invalid mobile redirect_uri.' } },
      { status: 400 }
    );
  }

  const provider: OAuthProvider = rawProvider;
  const origin = getRequestOrigin(req);
  const callbackUrl = `${origin}/api/auth/mobile/callback?provider=${provider}`;

  if (provider === 'google') {
    const clientId = process.env.GOOGLE_CLIENT_ID?.trim();
    const clientSecret = process.env.GOOGLE_CLIENT_SECRET?.trim();
    if (!clientId || !clientSecret) {
      return buildMobileErrorRedirect(
        redirectUri,
        'google',
        'missing_oauth_credentials',
        `Google OAuth is ready on the backend, but GOOGLE_CLIENT_ID and GOOGLE_CLIENT_SECRET are empty in .env. Register redirect URI: ${callbackUrl}`
      );
    }

    const state = signOAuthState({ provider: 'google', redirectUri });
    const authUrl = new URL('https://accounts.google.com/o/oauth2/v2/auth');
    authUrl.searchParams.set('client_id', clientId);
    authUrl.searchParams.set('redirect_uri', callbackUrl);
    authUrl.searchParams.set('response_type', 'code');
    authUrl.searchParams.set('scope', 'openid email profile');
    authUrl.searchParams.set('access_type', 'offline');
    authUrl.searchParams.set('prompt', 'consent');
    authUrl.searchParams.set('state', state);

    return NextResponse.redirect(authUrl.toString());
  }

  const clientId = process.env.GITHUB_CLIENT_ID?.trim();
  const clientSecret = process.env.GITHUB_CLIENT_SECRET?.trim();
  if (!clientId || !clientSecret) {
    return buildMobileErrorRedirect(
      redirectUri,
      'github',
      'missing_oauth_credentials',
      `GitHub OAuth is ready on the backend, but GITHUB_CLIENT_ID and GITHUB_CLIENT_SECRET are empty in .env. Register callback URL: ${callbackUrl}`
    );
  }

  const state = signOAuthState({ provider: 'github', redirectUri });
  const authUrl = new URL('https://github.com/login/oauth/authorize');
  authUrl.searchParams.set('client_id', clientId);
  authUrl.searchParams.set('redirect_uri', callbackUrl);
  authUrl.searchParams.set('scope', 'read:user user:email');
  authUrl.searchParams.set('state', state);

  return NextResponse.redirect(authUrl.toString());
}
