# GRIO — Complete React/Next.js to Flutter Android Migration Report

**Project:** GRIO (Platform-Native Anti-Slop Content Engine)  
**Target Directory:** `GRIO_App/`  
**Original Repository Status:** 100% Preserved (Read-Only)  
**Report Date:** 2026-11-27

---

## 1. Executive Summary

This report documents the complete technical analysis of the original GRIO Next.js 14 / React 18 / Node.js / Prisma / Python AI repository and maps every screen, component, API contract, data model, business rule, and AI pipeline to its native Flutter Android implementation inside `GRIO_App/`.

The original backend (`src/app/api/**`, `src/lib/**`, `prisma/schema.prisma`, `agents/**`, `agentsGRIO/**`, `SKILLS grio/**`) remains completely unmodified. `GRIO_App` communicates directly with the existing Next.js API server via Dio HTTP and real-time Server-Sent Events (SSE).

---

## 2. Original Repository Inventory & Architecture

### 2.1 Technology Stack (Original vs. Flutter Migration)
| Layer | Original Implementation | Flutter Migration (`GRIO_App/`) |
| :--- | :--- | :--- |
| **UI Framework** | Next.js 14 App Router + React 18 | Flutter (Dart 3.13+) + Material Design 3 |
| **Styling / Design** | Tailwind CSS (`tailwind.config.ts`, `DESIGN.md`) | `GrioColors` + `GrioTheme` (Apple Dark UI tokens) |
| **State Management** | React `useState` / `useCallback` / `useRef` | Riverpod (`StateNotifierProvider`, `Provider`) |
| **Navigation** | Next.js App Router (`/`, `/history`, `/?campaignId=`) | `GoRouter` with stateful shell & deep-link routes |
| **HTTP & Streaming** | Browser `fetch` + `ReadableStream` SSE parser | `Dio` + custom `SseClient` (`ResponseType.stream`) |
| **Persistence / Auth** | `src/lib/auth.ts` (dev-user-001 fallback) | `flutter_secure_storage` + `AuthService` |
| **Backend & AI** | Node.js API routes + Python `orchestrator.py` & `refine.py` | Preserved unchanged; consumed via REST & SSE |

---

## 3. Complete Feature, Screen & Component Inventory

### 3.1 Original Frontend Pages & Components
| Original File | Purpose | Flutter Equivalent | Migration Status |
| :--- | :--- | :--- | :--- |
| `src/app/layout.tsx` & `globals.css` | Dark theme root, Inter typography, shimmer & focus tokens | `lib/app.dart`, `lib/core/theme/grio_theme.dart` | Migrated |
| `src/app/page.tsx` | Studio split-screen workspace, SSE dispatcher, `?campaignId=` hydration, retry, mobile tabs | `lib/screens/studio/studio_screen.dart`, `lib/providers/studio_provider.dart` | Migrated |
| `src/components/studio/StudioControls.tsx` | Topic (2000 chars), sample ideas, Angle dropdown (5), Audience (250 chars), Category filter, 14 Platform chips, Contextual sub-options, Generate CTA | `lib/screens/studio/studio_screen.dart`, `lib/widgets/sub_options_panel.dart` | Migrated |
| `src/components/studio/CategoryFilter.tsx` | 5 category pills: `all`, `video`, `communities`, `micro`, `launch` | `lib/widgets/category_filter_bar.dart` | Migrated |
| `src/components/studio/PlatformChips.tsx` | 14 brand-colored multi-select platform chips + Select All / Deselect | `lib/widgets/platform_chips_grid.dart` | Migrated |
| `src/components/studio/CampaignCard.tsx` | 5 lifecycle states (`skeleton`, `error`, `ready`, inline edit, AI refining pulse), debounced auto-save (`PUT /api/cards/:id`), 1-click copy checkmark, deterministic offline fallback | `lib/widgets/campaign_card_widget.dart`, `lib/screens/content/card_detail_editor_screen.dart` | Migrated |
| `src/components/studio/CardCanvas.tsx` | Progress counter, category tabs, Export dropdown (`.md`, `.txt`, Copy All), empty state | `lib/screens/studio/studio_screen.dart`, `lib/core/utils/markdown_compiler.dart` | Migrated |
| `src/app/history/page.tsx` | Campaign Library grid, search input, platform filter chips, delete confirmation, 480px slide-over inspection drawer, quick-copy, Open in Studio CTA | `lib/screens/history/history_screen.dart`, `lib/screens/history/campaign_details_screen.dart` | Migrated |
| `src/components/studio/types.ts` | 14 platform configs, brand colors, char limits, angle options, `SubOptionsState`, `CardState` | `lib/models/platform_config.dart`, `lib/core/constants/platform_constants.dart` | Migrated |

### 3.2 Additional Mobile-First Screens (Prompt & Spec Requirements)
| Screen | Purpose | Flutter File | Status |
| :--- | :--- | :--- | :--- |
| **Splash Screen** | Branded startup, secure storage hydration, backend connectivity check | `lib/screens/splash/splash_screen.dart` | Implemented |
| **Authentication Screen** | Sign-in / Register / Dev Session flow with backend OAuth gap disclosure | `lib/screens/authentication/auth_screen.dart` | Implemented |
| **Main Dashboard** | Quick stats, recent campaigns, 14-network status, quick-launch actions | `lib/screens/dashboard/dashboard_screen.dart` | Implemented |
| **AI Generation Progress** | Real-time SSE per-platform progress tracker & cancel control | `lib/screens/generation/generation_progress_sheet.dart` | Implemented |
| **Card Full-Screen Editor** | Distraction-free editing, all 5 AI refine actions (`punchier_hook`, `shorter`, `casual`, `regenerate`, `deslop`), audit logs | `lib/screens/content/card_detail_editor_screen.dart` | Implemented |
| **User Profile** | Active user info, brand voice & default audience preferences, sign out | `lib/screens/profile/profile_screen.dart` | Implemented |
| **Settings** | Backend Base URL (`10.0.2.2:3000` / custom LAN URL), connection tester, theme mode, timeouts | `lib/screens/settings/settings_screen.dart` | Implemented |

---

## 4. Complete Backend API & Database Inventory

### 4.1 Prisma Models (`prisma/schema.prisma`)
- `User` (`id`, `email`, `name`, `image`, `createdAt`, `updatedAt`)
- `Account` (`id`, `userId`, `type`, `provider`, `providerAccountId`, tokens)
- `Session` (`id`, `sessionToken`, `userId`, `expires`)
- `Campaign` (`id`, `userId`, `personaId`, `topic`, `targetAudience`, `angleStyle`, `status` [`GENERATING`, `COMPLETED`, `PARTIALLY_FAILED`, `FAILED`], `cards[]`, `createdAt`, `updatedAt`)
- `CampaignCard` (`id`, `campaignId`, `platform`, `formatType`, `subOptions` [JSON], `contentRaw`, `contentEdited`, `auditStatus` [`PASSED`, `WARN`, `REMEDIATED`], `auditLogs`, `charCount`, `createdAt`, `updatedAt`)

### 4.2 Existing Node.js API Endpoints
| Method | Path | Request | Response | Auth & Notes |
| :--- | :--- | :--- | :--- | :--- |
| `GET` | `/api/campaigns` | Query: `?page=1&limit=20` or `?all=true` | `{ campaigns: Campaign[], meta: { total, page, limit, totalPages } }` | Scoped to `getAuthenticatedUser()` (`dev-user-001` fallback) |
| `POST` | `/api/campaigns/generate` | `{ topic (1..2000), angleStyle (1..50), targetAudience? (<=250), platforms: [{ platform, subOptions? }] }` | SSE `text/event-stream`: `init`, `card_ready`, `card_error`, `complete` | Spawns `agents/orchestrator.py` via `src/lib/bridge.ts` (60s timeout) |
| `GET` | `/api/campaigns/[id]` | Path param `id` | `{ campaign, ...campaign }` (includes `cards[]`) | Returns `404` if not found or wrong user |
| `DELETE` | `/api/campaigns/[id]` | Path param `id` | `{ success: true, deletedId }` | Cascades delete to `CampaignCard` |
| `PUT` | `/api/cards/[id]` | `{ contentEdited: string }` | Updated `CampaignCard` JSON | Recalculates `charCount` server-side |
| `POST` | `/api/cards/[id]/refine` | `{ action: "punchier_hook" \| "shorter" \| "casual" \| "regenerate" \| "deslop", currentContent, platform }` | `{ success: true, card, contentEdited, auditStatus, auditLogs }` | Spawns `agents/refine.py` (15s timeout); `deslop` clears `OPENAI_API_KEY` for deterministic scrub |

### 4.3 Discovered Backend Gaps (Read-Only Backend Constraint)
Because original files outside `GRIO_App/` are strictly read-only, the following gaps found in the original Next.js backend are documented here for founder review before any backend changes are made:

1. **Missing Mobile/Web Authentication Endpoints (`/api/auth/*`):**
   - `docs/01-prd.md` and `docs/02-trd.md` specify NextAuth Google & GitHub OAuth (`/api/auth/[...nextauth]`), login, and registration.
   - However, in `src/app/api/`, no `auth/` route exists; `src/lib/auth.ts` deterministically upserts `dev-user-001` (`dev@grio.local`, `Developer User`).
   - **Mobile Requirement:** A bearer-token / JWT mobile auth endpoint (`POST /api/auth/login`, `POST /api/auth/register`, `POST /api/auth/oauth/mobile`, `GET /api/auth/me`) is needed if multi-user production auth is desired on Android.
   - **Current Flutter Handling:** `AuthScreen` and `AuthService` support continuing with the active backend Development Session (`dev-user-001`) and store a local session token in `flutter_secure_storage`, while clearly displaying the OAuth backend gap if the user attempts Google/GitHub sign-in without a backend auth route.

2. **Missing Server-Side Export Endpoint (`GET /api/campaigns/[id]/export`):**
   - Specified as `API-07` in `docs/02-trd.md`, implemented client-side in `CardCanvas.tsx`.
   - **Current Flutter Handling:** Implemented identically in `MarkdownCompiler` (`lib/core/utils/markdown_compiler.dart`) + native Android file export & share sheet (`share_plus` + `path_provider`).

3. **Missing User Profile / Brand Voice Persistence Endpoint (`/api/user/profile`, `/api/brand-voice`):**
   - `SKILLS grio/brand-discovery` and `brand-voice` exist as AI instruction markdowns, and `Campaign.personaId` is reserved in Prisma, but no REST API exists to persist user brand voice profiles.
   - **Current Flutter Handling:** Brand Voice and Default Audience preferences are persisted securely on-device via `flutter_secure_storage` and appended safely into campaign context (`targetAudience` / prompt context) when enabled, without altering backend schemas.

---

## 5. All 14 AI Platform Generators Preserved

All 14 Python platform generators (`agents/platforms/*.py`), personas (`agentsGRIO/*.md`), skills (`SKILLS grio/**`), and the 3-stage anti-slop engine (`deslop.py`, `policy.py`, `critic.py`) are preserved untouched and invoked via `POST /api/campaigns/generate` and `POST /api/cards/[id]/refine`:

1. **YouTube** (`youtube.py`) — Shorts (<60s) 9-beat retention flow vs. Long-Form chapter breakdown (`isShort`)
2. **TikTok** (`tiktok.py`) — <60s vertical script, 0–3s hook, OST overlays, seamless loop CTA (`isShort`)
3. **Instagram** (`instagram.py`) — Reel script vs. 6-slide Carousel blueprint (`mode: 'reel' | 'carousel'`, 2,200 char limit)
4. **Reddit** (`reddit.py`) — 90/10 value-to-promo, zero body links, raw markdown (`subreddit`, `mode`)
5. **Indie Hackers** (`indie_hackers.py`) — Milestone / Experiment / Ask IH growth logs (`mode`)
6. **Hacker News** (`hacker_news.py`) — 8-stage Show HN / technical brief, zero marketing adjectives (`mode`)
7. **LinkedIn** (`linkedin.py`) — Canonical THBM Method, `<= 140` char hook, `[Media Pairing]`, 3,000 char limit
8. **X / Twitter** (`x.py`) — Single Tweet (`<= 280` chars) vs. Numbered Thread (`isThread`)
9. **Threads** (`threads.py`) — Conversational post/thread (`<= 500` chars, zero hashtag spam, `isThread`)
10. **Facebook** (`facebook.py`) — Mobile-scannable 1–2 sentence paragraphs, zero body links
11. **Medium** (`medium.py`) — Multi-act long-form reflective essay
12. **Quora** (`quora.py`) — Direct tactical answer first + empirical case study
13. **Product Hunt** (`product_hunt.py`) — `< 60` char tagline, problem-solution pitch, Maker first comment
14. **BetaList** (`betalist.py`) — Value proposition, early adopter profile, beta tester call
