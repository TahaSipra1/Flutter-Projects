# GRIO Global Production Deployment Guide

This guide deploys the GRIO backend (`Next.js 14` + `Prisma PostgreSQL` + `Python 3.11 AI Engine`) to a publicly accessible permanent HTTPS domain so `GRIO_App` works globally on Wi-Fi, 4G/5G, and any Android device.

---

## Why a Container Host Is Required

GRIO executes Python AI agents (`agents/orchestrator.py` and `agents/refine.py`) as child processes via `src/lib/bridge.ts` and streams SSE responses up to 60 seconds. Use a container-capable host such as **Railway**, **Render**, or **Fly.io** (provided via [`Dockerfile`](../Dockerfile), [`railway.toml`](../railway.toml), and [`render.yaml`](../render.yaml)).

---

## Option A: Deploy to Railway

1. Create a Git repository in the project root (without committing `.env`) and push to GitHub, or install the Railway CLI (`npm i -g @railway/cli && railway login`).
2. Create a new Railway project from this directory (Railway automatically detects `Dockerfile` + `railway.toml`).
3. Set these **Environment Variables** in Railway:
   - `DATABASE_URL` — Your cloud PostgreSQL connection string (`db.prisma.io`)
   - `AUTH_SECRET` — A strong random secret (`openssl rand -hex 32`)
   - `OPENAI_API_KEY` — Your LLM API key (or leave empty for built-in template fallback)
   - `OPENAI_BASE_URL` — `https://api.openai.com/v1` (or Gemini/Groq/OpenRouter OpenAI-compatible URL)
   - `MODEL_NAME` — `gpt-4o` (or your chosen model)
   - `GOOGLE_CLIENT_ID` & `GOOGLE_CLIENT_SECRET`
   - `GITHUB_CLIENT_ID` & `GITHUB_CLIENT_SECRET`
4. Generate a public HTTPS domain in Railway (e.g. `https://grio-production.up.railway.app`).
5. Verify health endpoint:
   ```bash
   curl https://grio-production.up.railway.app/api/health
   ```
   Expected response: `{"ok":true,"service":"grio-backend","database":"connected",...}`.

---

## Option B: Deploy to Render

1. Push the repository to GitHub (ensure `.env` is ignored by `.gitignore`).
2. In Render Dashboard -> **New +** -> **Blueprint**, select the repository (uses [`render.yaml`](../render.yaml) and [`Dockerfile`](../Dockerfile)).
3. Fill in `DATABASE_URL`, `OPENAI_API_KEY`, and OAuth credentials when prompted.
4. Once live at `https://<your-service>.onrender.com`, verify `/api/health`.

---

## Configure Google & GitHub OAuth for Production Domain

Replace `<PUBLIC_HTTPS_ORIGIN>` with your deployed URL (e.g. `https://grio-production.up.railway.app`):

- **Google Cloud Console Authorized Redirect URI:**
  `<PUBLIC_HTTPS_ORIGIN>/api/auth/mobile/callback?provider=google`
- **GitHub OAuth App Authorization Callback URL:**
  `<PUBLIC_HTTPS_ORIGIN>/api/auth/mobile/callback?provider=github`

---

## Build the Global Production Android APK

Once your backend is live at `https://your-domain.com`, build the release APK with the production URL baked in:

```bash
cd GRIO_App
flutter build apk --release --dart-define=GRIO_API_URL=https://your-domain.com
```

Output APK:
`GRIO_App/build/app/outputs/flutter-apk/app-release.apk`

Every device installing this APK will connect directly over HTTPS from any Wi-Fi or 4G/5G network worldwide.
