# GRIO Flutter Feature Checklist

Legend: `[ ]` Pending | `[x]` Complete (Implemented & Tested)

## Core Architecture & Design
- [x] Apple-Grade Dark UI tokens (`#121212` canvas, `#1C1C1C` surface, `#242424` elevated, `#1D8CD8` accent, `#303031` borders)
- [x] Optional Light UI theme tokens from `DESIGN.md`
- [x] Zero third-party toast libraries (inline feedback banners & button checkmark transitions)
- [x] Riverpod 3.x state management & GoRouter navigation
- [x] Secure token & preference storage (`flutter_secure_storage`)

## Screens
- [x] Splash Screen
- [x] Authentication / Login Screen (with dev session & backend OAuth gap disclosure)
- [x] Main Dashboard Screen
- [x] AI Content Studio Screen (Configure & Canvas tabs on mobile; split-screen on tablet)
- [x] AI Generation Progress Sheet (real SSE progress & cancellation)
- [x] Card Detail & Full-Screen Content Editor Screen
- [x] Campaign History Screen (search, platform filter, delete confirmation)
- [x] Campaign Details Screen (inspection, quick copy, Open in Studio)
- [x] User Profile & Brand Voice Screen
- [x] Settings Screen (Backend API URL, connection test, theme, timeouts)

## 14 Platform Generators & Sub-Options
- [x] YouTube (Shorts `<60s` vs Long-Form)
- [x] TikTok (Short-form toggle)
- [x] Instagram (Reel Script vs 6-Slide Carousel, 2,200 char limit)
- [x] Reddit (Subreddit `r/` input, Profile vs Subreddit mode)
- [x] Indie Hackers (Milestone / Experiment / Ask IH)
- [x] Hacker News (Show HN / Tech Brief)
- [x] LinkedIn (THBM Method, 3,000 char limit)
- [x] X / Twitter (Single Tweet vs Numbered Thread, 280 char limit)
- [x] Threads (Single vs Thread, 500 char limit)
- [x] Facebook (Group Discussion, 1-2 sentence mobile scannability)
- [x] Medium (Long-Form Reflective Essay)
- [x] Quora (Authoritative Q&A)
- [x] Product Hunt (Launch Copy, `<60` char tagline)
- [x] BetaList (Early-Access Beta Pitch)

## Backend API & AI Integration
- [x] `POST /api/campaigns/generate` (SSE `init`, `card_ready`, `card_error`, `complete`)
- [x] `GET /api/campaigns` (History retrieval)
- [x] `GET /api/campaigns/[id]` (Hydrate campaign into Studio / Details)
- [x] `DELETE /api/campaigns/[id]` (Delete campaign with confirmation)
- [x] `PUT /api/cards/[id]` (Debounced auto-save & manual save)
- [x] `POST /api/cards/[id]/refine` (`punchier_hook`, `shorter`, `casual`, `regenerate`, `deslop`)
- [x] Single-platform retry on error
- [x] Export Campaign (`.md`, `.txt`, Copy All to clipboard)
