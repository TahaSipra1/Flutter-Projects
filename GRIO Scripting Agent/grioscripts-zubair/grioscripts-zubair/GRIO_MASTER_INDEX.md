# GRIO Master System Index & Software Architect Playbook

> **Purpose:** This document is the single source of truth, autonomous work order, and self-driving execution blueprint for the GRIO system. Any AI agent—specifically the **Principal Software Architect (`01-software-architect.md`)**—must read this playbook to understand the entire system and build GRIO step-by-step, feature-by-feature, pipeline-by-pipeline.

---

## 🤖 1. Operating Directive for Principal Software Architect (`01-software-architect.md`)

```text
================================================================================
DIRECTIVE TO THE PRINCIPAL SOFTWARE ARCHITECT:
When the user instructs you: "Go and consult GRIO_MASTER_INDEX.md" (or "Build GRIO"):

1. READ THIS PLAYBOOK FROM TOP TO BOTTOM.
2. INSPECT THE REPOSITORY (E:\GRIOSCRIPT) TO DETERMINE CURRENT IMPLEMENTATION STATE.
3. IDENTIFY THE FIRST INCOMPLETE STEP on the 19-Step Master Roadmap below.
4. EXECUTE YOUR BUILT-IN 8-STEP ENGINEERING WORKFLOW FOR THAT STEP:
   - Step 1: Align with the relevant specifications linked in this document.
   - Step 2: Discuss any critical edge-cases with the founder.
   - Step 3-5: Formulate your architectural plan and recommendations.
   - Step 6: Select your specialist roster (Frontend, Backend, DB, AI, QA, Code Review, Security).
   - Step 7: Issue sequential, looping execution dispatches to your specialist chats.
   - Step 8: Verify the implementation on disk and update documentation.
5. ADVANCE SEQUENTIALLY TO THE NEXT STEP ON THE ROADMAP. Never skip ahead.
================================================================================
```

---

## 🚀 2. Master Step-by-Step Implementation Roadmap

The Architect must execute the development of GRIO across the following **19 sequential steps**:

### 🧱 Phase 1: Core Foundation & Database
* [ ] **Step 1: Next.js 14 Workspace & Project Foundation**  
  * *Goal:* Initialize Next.js 14 App Router skeleton with TypeScript, Tailwind CSS, Lucide React, and Apple Dark theme tokens (`#121212`, `#1C1C1C`, `#1D8CD8`).  
  * *Specs:* [`docs/02-trd.md`](file:///e:/GRIOSCRIPT/docs/02-trd.md), [`DESIGN.md`](file:///e:/GRIOSCRIPT/DESIGN.md).
* [ ] **Step 2: PostgreSQL Database & Prisma Migration**  
  * *Goal:* Verify and migrate [`prisma/schema.prisma`](file:///e:/GRIOSCRIPT/prisma/schema.prisma) (`User`, `Account`, `Session`, `Campaign`, `CampaignCard`) against PostgreSQL. Verify cascade deletes, UUIDs, and indexes.  
  * *Specs:* [`prisma/schema.prisma`](file:///e:/GRIOSCRIPT/prisma/schema.prisma), [`docs/02-trd.md`](file:///e:/GRIOSCRIPT/docs/02-trd.md).
* [ ] **Step 3: Node-to-Python stdio Bridge & SSE Protocol**  
  * *Goal:* Build `src/lib/bridge.ts` using `child_process.spawn` to communicate with Python over stdio with NDJSON and enforce the 60-second execution hard timeout. Set up `POST /api/campaigns/generate` SSE endpoint.  
  * *Specs:* [`docs/03-backend-architecture.md`](file:///e:/GRIOSCRIPT/docs/03-backend-architecture.md), [`docs/02-trd.md`](file:///e:/GRIOSCRIPT/docs/02-trd.md).

---

### 🧠 Phase 2: Python AI Engine & 3-Stage Anti-Slop Core
* [ ] **Step 4: Python Agent Runtime & Dynamic Loader**  
  * *Goal:* Build `agents/config.py` (reads `OPENAI_BASE_URL` & `OPENAI_API_KEY`) and dynamic markdown persona loader capable of reading any file from [`agentsGRIO/`](file:///e:/GRIOSCRIPT/agentsGRIO/) and [`SKILLS grio/`](file:///e:/GRIOSCRIPT/SKILLS%20grio/).  
  * *Specs:* [`docs/05-adk-agents-spec.md`](file:///e:/GRIOSCRIPT/docs/05-adk-agents-spec.md), [`docs/03-backend-architecture.md`](file:///e:/GRIOSCRIPT/docs/03-backend-architecture.md).
* [ ] **Step 5: 3-Stage Safety Engine (`deslop.py`, `policy.py`, `critic.py`)**  
  * *Goal:* Build Stage 1 (`agents/core/deslop.py` implementing SlopMonster root stemmer, Windows Unicode normalizer, and banned buzzwords), Stage 2 (`agents/core/policy.py` platform constraints), and Stage 3 (`agents/core/critic.py` 45-point `eval.md` + 3-pass cleanser loop).  
  * *Specs:* [`docs/05-adk-agents-spec.md`](file:///e:/GRIOSCRIPT/docs/05-adk-agents-spec.md), [`SKILLS grio/no-ai-slop/`](file:///e:/GRIOSCRIPT/SKILLS%20grio/no-ai-slop/).
* [ ] **Step 6: Master Concurrency Orchestrator (`orchestrator.py`)**  
  * *Goal:* Build `agents/orchestrator.py` managing `asyncio.Semaphore(6)` concurrency, coordinating platform generators, streaming NDJSON output over `stdout`, and handling graceful error recovery.  
  * *Specs:* [`docs/03-backend-architecture.md`](file:///e:/GRIOSCRIPT/docs/03-backend-architecture.md), [`docs/05-adk-agents-spec.md`](file:///e:/GRIOSCRIPT/docs/05-adk-agents-spec.md).

---

### 📡 Phase 3: The 14 Platform Pipelines (Pipeline-by-Pipeline Rollout)
The Architect must build, wire, and test each of the 14 platform generators **one by one**:

* [ ] **Step 7: Pipeline 1 — YouTube (Shorts & Long-Form)**  
  * *Agent:* [`agentsGRIO/marketing-content-creator.md`](file:///e:/GRIOSCRIPT/agentsGRIO/marketing-content-creator.md)  
  * *Skills:* [`SKILLS grio/video-scripting/SKILL.md`](file:///e:/GRIOSCRIPT/SKILLS%20grio/video-scripting/SKILL.md), [`SKILLS grio/seo/SKILL.md`](file:///e:/GRIOSCRIPT/SKILLS%20grio/seo/SKILL.md)  
  * *Rules:* 9-beat retention flow, chapter timestamps, visual B-roll cues, spoken audio, search tags.
* [ ] **Step 8: Pipeline 2 — TikTok**  
  * *Agent:* [`agentsGRIO/marketing-tiktok-strategist.md`](file:///e:/GRIOSCRIPT/agentsGRIO/marketing-tiktok-strategist.md)  
  * *Skills:* [`SKILLS grio/video-scripting/SKILL.md`](file:///e:/GRIOSCRIPT/SKILLS%20grio/video-scripting/SKILL.md)  
  * *Rules:* 0-3s hook, fast voiceover pacing, on-screen text (OST) overlays, seamless loop CTA.
* [ ] **Step 9: Pipeline 3 — Instagram (Reels & Carousels)**  
  * *Agent:* [`agentsGRIO/marketing-instagram-curator.md`](file:///e:/GRIOSCRIPT/agentsGRIO/marketing-instagram-curator.md)  
  * *Skills:* [`SKILLS grio/video-scripting/SKILL.md`](file:///e:/GRIOSCRIPT/SKILLS%20grio/video-scripting/SKILL.md), [`SKILLS grio/crosspost/SKILL.md`](file:///e:/GRIOSCRIPT/SKILLS%20grio/crosspost/SKILL.md)  
  * *Rules:* Reel visual/audio directions or 6-slide carousel narrative with aesthetic caption copy.
* [ ] **Step 10: Pipeline 4 — Reddit (Profile vs. Subreddit)**  
  * *Agent:* [`agentsGRIO/marketing-reddit-community-builder.md`](file:///e:/GRIOSCRIPT/agentsGRIO/marketing-reddit-community-builder.md)  
  * *Skills:* [`SKILLS grio/storytelling/SKILL.md`](file:///e:/GRIOSCRIPT/SKILLS%20grio/storytelling/SKILL.md)  
  * *Rules:* 11-stage narrative arc, 90/10 value-to-promo rule, zero body sales links, raw markdown.
* [ ] **Step 11: Pipeline 5 — Indie Hackers**  
  * *Agent:* [`agentsGRIO/marketing-indie-hackers-builder.md`](file:///e:/GRIOSCRIPT/agentsGRIO/marketing-indie-hackers-builder.md)  
  * *Skills:* [`SKILLS grio/storytelling/SKILL.md`](file:///e:/GRIOSCRIPT/SKILLS%20grio/storytelling/SKILL.md), [`SKILLS grio/growth-log/SKILL.md`](file:///e:/GRIOSCRIPT/SKILLS%20grio/growth-log/SKILL.md)  
  * *Rules:* Transparent revenue/metric receipts, failed experiments before wins, peer discussion ending.
* [ ] **Step 12: Pipeline 6 — Hacker News**  
  * *Agent:* [`agentsGRIO/marketing-hacker-news-specialist.md`](file:///e:/GRIOSCRIPT/agentsGRIO/marketing-hacker-news-specialist.md)  
  * *Skills:* [`SKILLS grio/no-ai-slop/SKILL.md`](file:///e:/GRIOSCRIPT/SKILLS%20grio/no-ai-slop/SKILL.md)  
  * *Rules:* **8-Stage Flow** (Title, Opening, Context, Investigation, Evidence, Insights, Conclusion, Sources), neutral titles (`[video]`/`[pdf]`), zero marketing adjectives, human compliance disclaimer.
* [ ] **Step 13: Pipeline 7 — LinkedIn**  
  * *Agent:* [`agentsGRIO/marketing-linkedin-content-creator.md`](file:///e:/GRIOSCRIPT/agentsGRIO/marketing-linkedin-content-creator.md)  
  * *Skills:* [`SKILLS grio/no-ai-slop/SKILL.md`](file:///e:/GRIOSCRIPT/SKILLS%20grio/no-ai-slop/SKILL.md)  
  * *Rules:* **Canonical THBM Method** (Topic anchor, curiosity-gap hooks, Context ➔ Value ➔ Payoff, above-the-fold media pairing recommendation).
* [ ] **Step 14: Pipeline 8 — X / Twitter (Single Post vs. Thread)**  
  * *Agent:* [`agentsGRIO/marketing-twitter-engager.md`](file:///e:/GRIOSCRIPT/agentsGRIO/marketing-twitter-engager.md)  
  * *Skills:* [`SKILLS grio/x-api/SKILL.md`](file:///e:/GRIOSCRIPT/SKILLS%20grio/x-api/SKILL.md)  
  * *Rules:* $\le 280$ chars per tweet, numbered (1/X), high idea density, zero introductory fluff.
* [ ] **Step 15: Pipeline 9 — Threads**  
  * *Agent:* [`agentsGRIO/marketing-twitter-engager.md`](file:///e:/GRIOSCRIPT/agentsGRIO/marketing-twitter-engager.md)  
  * *Skills:* [`SKILLS grio/no-ai-slop/SKILL.md`](file:///e:/GRIOSCRIPT/SKILLS%20grio/no-ai-slop/SKILL.md)  
  * *Rules:* Conversational, relaxed cadence, zero hashtag spam, engaging question hooks.
* [ ] **Step 16: Pipeline 10 — Facebook Community Groups**  
  * *Agent:* [`agentsGRIO/marketing-facebook-community-strategist.md`](file:///e:/GRIOSCRIPT/agentsGRIO/marketing-facebook-community-strategist.md)  
  * *Skills:* [`SKILLS grio/storytelling/SKILL.md`](file:///e:/GRIOSCRIPT/SKILLS%20grio/storytelling/SKILL.md)  
  * *Rules:* Mobile scannability (1-2 sentences/para), zero links in body (first-comment reminder).
* [ ] **Step 17: Pipeline 11 — Medium (Long-Form Essay)**  
  * *Agent:* [`agentsGRIO/marketing-content-creator.md`](file:///e:/GRIOSCRIPT/agentsGRIO/marketing-content-creator.md)  
  * *Skills:* [`SKILLS grio/storytelling/SKILL.md`](file:///e:/GRIOSCRIPT/SKILLS%20grio/storytelling/SKILL.md), [`SKILLS grio/seo/SKILL.md`](file:///e:/GRIOSCRIPT/SKILLS%20grio/seo/SKILL.md)  
  * *Rules:* 1,200–2,000 word multi-act reflection, clear subheadings, thematic depth.
* [ ] **Step 18: Pipeline 12 — Quora (Authoritative Q&A)**  
  * *Agent:* [`agentsGRIO/marketing-content-creator.md`](file:///e:/GRIOSCRIPT/agentsGRIO/marketing-content-creator.md)  
  * *Skills:* [`SKILLS grio/storytelling/SKILL.md`](file:///e:/GRIOSCRIPT/SKILLS%20grio/storytelling/SKILL.md)  
  * *Rules:* Direct tactical answer first ➔ Followed by detailed case-study story.
* [ ] **Step 19: Pipeline 13 — Product Hunt**  
  * *Agent:* [`agentsGRIO/marketing-growth-hacker.md`](file:///e:/GRIOSCRIPT/agentsGRIO/marketing-growth-hacker.md)  
  * *Skills:* [`SKILLS grio/marketing-campaign/SKILL.md`](file:///e:/GRIOSCRIPT/SKILLS%20grio/marketing-campaign/SKILL.md)  
  * *Rules:* Punchy tagline (<60 chars), Maker first comment, problem-solution pitch.
* [ ] **Step 20: Pipeline 14 — BetaList**  
  * *Agent:* [`agentsGRIO/marketing-growth-hacker.md`](file:///e:/GRIOSCRIPT/agentsGRIO/marketing-growth-hacker.md)  
  * *Skills:* [`SKILLS grio/marketing-campaign/SKILL.md`](file:///e:/GRIOSCRIPT/SKILLS%20grio/marketing-campaign/SKILL.md)  
  * *Rules:* Early-stage value summary, target early adopter profile, call for early testers.

---

### 🖥️ Phase 4: Studio 2-Panel Split-Screen Frontend & SSE Canvas
* [ ] **Step 21: Studio Layout & Left Controls Panel (380px)**  
  * *Goal:* Fixed 380px sidebar with Topic textarea, Audience input, Angle selector, and 14 brand-accurate platform toggles.  
  * *Specs:* [`docs/04-ui-ux-flows.md`](file:///e:/GRIOSCRIPT/docs/04-ui-ux-flows.md), [`DESIGN.md`](file:///e:/GRIOSCRIPT/DESIGN.md).
* [ ] **Step 22: Progressive Live Card Canvas (Right Panel)**  
  * *Goal:* EventSource consumer rendering cards progressively via SSE with Apple-grade spring transitions, 5 card lifecycle states, and Category Filter Pills (*All, Video, Communities, Micro, Launch*).  
  * *Specs:* [`docs/04-ui-ux-flows.md`](file:///e:/GRIOSCRIPT/docs/04-ui-ux-flows.md), [`DESIGN.md`](file:///e:/GRIOSCRIPT/DESIGN.md).
* [ ] **Step 23: Inline Card Editing & 1-Click Copy with Native Feedback**  
  * *Goal:* In-place textarea editing of `contentEdited`, character counter, 1-click copy with **inline button checkmark transition** (Strict ban on 3rd-party toasts). Batch Markdown/TXT export.  
  * *Specs:* [`docs/04-ui-ux-flows.md`](file:///e:/GRIOSCRIPT/docs/04-ui-ux-flows.md), [`DESIGN.md`](file:///e:/GRIOSCRIPT/DESIGN.md).

---

### ⚡ Phase 5: Fast Single-Card Refinements & De-Slop Engine
* [ ] **Step 24: Single-Card Fast Refinement Script (`refine.py`)**  
  * *Goal:* Build `agents/refine.py` and `POST /api/campaigns/refine` executing isolated fast actions (*"Punchier Hook"*, *"Make Shorter"*, *"Adjust Tone"*).  
  * *Specs:* [`docs/03-backend-architecture.md`](file:///e:/GRIOSCRIPT/docs/03-backend-architecture.md).
* [ ] **Step 25: On-Demand `[ 🛡️ De-Slop ]` Engine**  
  * *Goal:* Wire the **`[ 🛡️ De-Slop ]`** quick-action button on canvas cards directly to [`agentsGRIO/quality-anti-slop-editor.md`](file:///e:/GRIOSCRIPT/agentsGRIO/quality-anti-slop-editor.md) executing the 3-pass cleanse engine with bulleted change notes.  
  * *Specs:* [`agentsGRIO/quality-anti-slop-editor.md`](file:///e:/GRIOSCRIPT/agentsGRIO/quality-anti-slop-editor.md), [`SKILLS grio/no-ai-slop/`](file:///e:/GRIOSCRIPT/SKILLS%20grio/no-ai-slop/).
* [ ] **Step 26: Historical Campaign Inspection Drawer (/history)**  
  * *Goal:* History table with 480px slide-over inspection drawer, quick-copy, and primary CTA to reload campaigns into Studio.  
  * *Specs:* [`docs/04-ui-ux-flows.md`](file:///e:/GRIOSCRIPT/docs/04-ui-ux-flows.md).

---

### 🛡️ Phase 6: Testing, Code Review & Security Hardening
* [ ] **Step 27: Automated Testing Suite (TDD & Playwright E2E)**  
  * *Goal:* Comprehensive unit tests for Python deslop/critic regexes, API route error handling, and Playwright browser journey tests for generation and card editing.  
  * *Specs:* [`agents/06-qa-automation-engineer.md`](file:///e:/GRIOSCRIPT/agents/06-qa-automation-engineer.md).
* [ ] **Step 28: Code Review Gatekeeper & Static Analysis**  
  * *Goal:* Zero TypeScript errors (`npx tsc --noEmit`), zero lint errors, code smell elimination.  
  * *Specs:* [`agents/07-code-review-gatekeeper.md`](file:///e:/GRIOSCRIPT/agents/07-code-review-gatekeeper.md).
* [ ] **Step 29: OWASP Security Audit & Vulnerability Penetration**  
  * *Goal:* BOLA/IDOR protection, input sanitization, CSRF, and rate limiting validation.  
  * *Specs:* [`agents/08-security-pentest-agent.md`](file:///e:/GRIOSCRIPT/agents/08-security-pentest-agent.md).

---

## 🧭 3. Authoritative Specification Map (Where to Find Details)

| Domain | Primary Master Document | Key Technical Invariants |
| :--- | :--- | :--- |
| **Product & Features** | [`docs/01-prd.md`](file:///e:/GRIOSCRIPT/docs/01-prd.md) | 14 platforms, 4 format archetypes, MVP boundaries (no direct auto-posting, no media rendering). |
| **Database & Stack** | [`docs/02-trd.md`](file:///e:/GRIOSCRIPT/docs/02-trd.md) | Next.js 14, PostgreSQL, Prisma schema, NextAuth Google/GitHub OAuth, SSE streaming contracts. |
| **Backend & Bridge** | [`docs/03-backend-architecture.md`](file:///e:/GRIOSCRIPT/docs/03-backend-architecture.md) | `src/lib/bridge.ts` stdio NDJSON spawn, `Semaphore(6)` concurrency, 60s hard timeout, `refine.py`. |
| **UI Design Tokens** | [`DESIGN.md`](file:///e:/GRIOSCRIPT/DESIGN.md) | `#121212` canvas, `#1C1C1C` surface, `#242424` elevated, `#1D8CD8` accent, 14px card corners. **STRICT RULE: No toasts**. |
| **Studio UX & Flows** | [`docs/04-ui-ux-flows.md`](file:///e:/GRIOSCRIPT/docs/04-ui-ux-flows.md) | Split-screen (380px fixed left panel, live dynamic card canvas), 5 card states, `/history` 480px drawer. |
| **Multi-Agent Spec** | [`docs/05-adk-agents-spec.md`](file:///e:/GRIOSCRIPT/docs/05-adk-agents-spec.md) | Dynamic persona loader from `agentsGRIO/`, skills from `SKILLS grio/`, 3-stage safety engine, Pydantic v2 schemas. |
| **Decision Ledger** | [`docs/project-knowledge.md`](file:///e:/GRIOSCRIPT/docs/project-knowledge.md) | Living ledger tracking confirmed architectural decisions `DEC-001` through `DEC-018`. |
| **Prisma Schema** | [`prisma/schema.prisma`](file:///e:/GRIOSCRIPT/prisma/schema.prisma) | Canonical PostgreSQL schema for `User`, `Account`, `Session`, `Campaign`, and `CampaignCard`. |

---

## 📜 4. Core System Invariants

1. **100% STANDALONE:** GRIO must run independently in `E:\GRIOSCRIPT` with zero runtime dependencies on RIO.
2. **Apple Dark Aesthetic:** Strictly adhere to [`DESIGN.md`](file:///e:/GRIOSCRIPT/DESIGN.md) tokens. Never introduce light mode, colorful borders, or third-party toast libraries (like `sonner`).
3. **Zero AI Slop:** Every card must pass through `deslop.py` (SlopMonster regexes) and `critic.py` (45-point `eval.md` + 3-pass cleanser) before streaming to the user.
4. **Strict Human Permission Gate:** The Software Architect must propose its architectural plan and receive founder approval before generating code or modifying specifications.
