# GRIO Project Knowledge Ledger

**Last Updated:** October 13, 2026  
**Current Phase:** Phase 5 (ADK Multi-Agent & Skills Blueprint Completed & Validated)

---

## A. Confirmed Facts
1. **Product Name:** GRIO.
2. **Relationship to Parent Project:** Standalone web-based spin-off / by-product of RIO.
3. **Operational Model:** 100% STANDALONE for MVP. Does not require RIO to be active, finished, or connected.
4. **Technology Stack:**
   - **Frontend:** Next.js 14 App Router, React 18, TypeScript, Tailwind CSS, Lucide React.
   - **Backend API:** Next.js Route Handlers (Node.js runtime), Zod validation.
   - **Database & ORM:** PostgreSQL + Prisma ORM.
   - **Auth:** NextAuth.js (Auth.js v5) with Google & GitHub OAuth.
   - **AI Multi-Agent Framework:** Python 3.11+ using Google ADK & OpenAI-compatible client.
   - **Python Directory Structure:** Standalone dedicated folder (`agents/`) with dynamic persona loader from `agency-agents/marketing/`.
   - **Node/Python Communication:** `child_process.spawn` streaming NDJSON over stdio (`src/lib/bridge.ts`).
   - **Real-Time Client Delivery:** Server-Sent Events (SSE) via `POST /api/campaigns/generate`.
5. **Supported Platforms (14):** Reddit, Quora, Instagram, TikTok, YouTube, Indie Hackers, Hacker News, LinkedIn, Product Hunt, BetaList, Medium, Facebook, X (Twitter), Threads.
6. **Workspace Scope:** Content drafting and editing workspace (inline editing, 1-click copy, AI refinements, batch export as `.md`/`.txt`).
7. **Business Model:** 100% Free access during MVP.

---

## B. Approved Decisions
- **DEC-001 (Progressive Card UX):** Cards stream/render asynchronously as each platform agent completes via SSE.
- **DEC-002 (Platform-Specific Toggles):**
  - Reddit: Profile Post (`u/`) vs. Specific Subreddit (`r/`).
  - X / Threads: Single Post vs. Thread.
  - YouTube: Shorts (<60s) vs. Long-form Script.
- **DEC-003 (Isolated Card Refinement):** AI quick-actions (*"Punchier Hook"*, *"Make Shorter"*, *"Adjust Tone"*, *"Regenerate"*) execute on the selected platform card only via fast single-card script (`agents/refine.py`).
- **DEC-004 (MVP Boundaries):** Direct social media API auto-publishing, media/thumbnail rendering, multi-user teams, and native mobile apps are strictly out of scope for MVP.
- **DEC-005 (Standalone Tech Harmony):** GRIO uses the same tech stack as RIO (Next.js, Prisma, Google ADK) so it can merge into RIO in the future with zero code rewrites, but operates 100% independently today.
- **DEC-006 (SSE Streaming Over WebSockets):** Chose Server-Sent Events (SSE) for simple, robust HTTP-native streaming without requiring WebSocket servers or Redis pub/sub.
- **DEC-007 (Node-to-Python stdio Bridge):** Next.js spawns `grio_orchestrator.py` via `child_process.spawn`, piping JSON to `stdin` and streaming NDJSON from `stdout`.
- **DEC-008 (Dedicated Agents Directory):** Python code lives in a separate `agents/` root directory.
- **DEC-009 (OpenAI-Compatible LLM Client):** Uses OpenAI-compatible client format (`OPENAI_BASE_URL` & `OPENAI_API_KEY`) for flexible hot-swapping between GPT-4o, Gemini, Groq, or OpenRouter.
- **DEC-010 (Concurrency & Timeout Limits):** Python uses `asyncio.Semaphore(6)` to limit simultaneous agent calls, and `src/lib/bridge.ts` enforces a 60-second total execution hard timeout.
- **DEC-011 (Studio Layout):** Option B Split-screen (380px fixed left input panel, dynamic multi-column live card canvas).
- **DEC-012 (Category Filter Pills):** Quick category selectors (*All*, *Video*, *Communities*, *Micro*, *Launch*) alongside the 14 brand-accurate chips.
- **DEC-013 (History Inspection Drawer):** Clicking historical campaigns opens a 480px slide-over inspection drawer with quick-copy, featuring a primary CTA to load the campaign into the Studio workspace.
- **DEC-014 (Native UI Feedback Standard):** Strictly adheres to `DESIGN.md` Apple Dark tokens; bans third-party toast libraries; uses inline button checkmark transitions for copy feedback.
- **DEC-015 (Dedicated `agentsGRIO/` Personas):** Agents are loaded at runtime directly from Markdown files in `agentsGRIO/`. Includes dedicated agents for Indie Hackers, Hacker News, and Facebook.
- **DEC-016 (Dedicated `SKILLS grio/` Engine):** Migrated and consolidated all GRIO skills into `SKILLS grio/` including `no-ai-slop` (with `eval.md`).
- **DEC-017 (Script & Content Pattern Routing):**
  - Universal Storytelling (11-stage arc + 14-point check) isolated as a standalone skill in `SKILLS grio/storytelling/SKILL.md`.
  - Universal Short-Form Video (9-beat retention flow + 7-point check) isolated as a standalone skill in `SKILLS grio/video-scripting/SKILL.md`.
  - Hacker News 8-stage script flow & compliance rule embedded directly into `agentsGRIO/marketing-hacker-news-specialist.md`.
  - LinkedIn THBM method (Topic, Hook, Context ➔ Value ➔ Payoff, Media pairing) embedded directly into `agentsGRIO/marketing-linkedin-content-creator.md`.
- **DEC-018 (Dedicated Anti-Slop ADK Agent):** Created a first-class autonomous copy chief agent in `agentsGRIO/quality-anti-slop-editor.md`. Functions both as the automated pipeline gatekeeper (executing the 3-pass cleansing engine) and as an on-demand interactive UI refiner via the `[ 🛡️ De-Slop ]` button on Studio canvas cards.

---

## C. The Core Script-Making Skills in `SKILLS grio/`
1. **`no-ai-slop`** — The ultimate anti-slop editor and 45-point `eval.md` rubric.
2. **`storytelling`** — Universal 11-stage narrative arc (Hook, Stakes, Conflict Dance, Payoff, Loop) + 14-point human quality check.
3. **`video-scripting`** — Universal 9-beat video retention flow (Hook, Lock In, Body Blocks, Rehooks, Lead Magnet CTA) + 7-point check.
4. **`content-engine`** — Platform-native drafting, one-claim-per-post, and hard bans.
5. **`crosspost`** — Multi-platform adaptation without repeating identical text.
6. **`brand-voice`** — Founder voice extraction and tone profiling.
7. **`growth-log`** — Build-in-public milestone & metric receipts formula.
8. **`x-api`** — Twitter/X character ceilings and numbered thread structures.
9. **`seo`** — Searchable titles and tags for YouTube, Medium, and Quora.
10. **`marketing-campaign`** — Launch narrative pacing for Product Hunt and BetaList.
11. **`brand-discovery`** — Comprehensive 8-part brand positioning & narrative synthesis reference library.

---

## D. Completed Documentation System
- `docs/01-prd.md` — Product Requirements Document (Baseline v1.0)
- `docs/02-trd.md` — Technical Requirements Document (Baseline v1.0)
- `docs/03-backend-architecture.md` — Backend Architecture Document (Baseline v1.0)
- `docs/04-ui-ux-flows.md` — UI/UX Flow Documentation (Baseline v1.0)
- `docs/05-adk-agents-spec.md` — ADK Multi-Agent & Prompt Blueprint (Baseline v1.0)
- `docs/project-knowledge.md` — Living Project Knowledge Ledger
