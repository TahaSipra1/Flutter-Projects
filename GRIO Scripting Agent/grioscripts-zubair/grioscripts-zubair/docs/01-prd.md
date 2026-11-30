# Product Requirements Document (PRD)

# Product Name: GRIO (Platform-Native Anti-Slop Content Engine)

**Document Version:** 1.0.0  
**Status:** Approved (Phase 1 Baseline)  
**Date:** October 13, 2026  
**Document Owner:** Senior Product Management & Architecture  
**Target Delivery Phase:** MVP (Phase 1)

---

## Table of Contents
1. [Executive Summary & Vision](#1-executive-summary--vision)
2. [Problem Statement & Market Opportunity](#2-problem-statement--market-opportunity)
3. [User Personas & Target Audience](#3-user-personas--target-audience)
4. [Scope & MVP Boundaries](#4-scope--mvp-boundaries)
5. [Platform Matrix & Format Archetypes](#5-platform-matrix--format-archetypes)
6. [Functional Requirements (FR)](#6-functional-requirements-fr)
7. [User Stories & Testable Acceptance Criteria](#7-user-stories--testable-acceptance-criteria)
8. [Non-Functional Requirements (NFR)](#8-non-functional-requirements-nfr)
9. [ADK Guardrail & Tonology Principles](#9-adk-guardrail--tonology-principles)
10. [Risks, Assumptions & Future Roadmap](#10-risks-assumptions--future-roadmap)

---

## 1. Executive Summary & Vision

### 1.1 Product Vision
**GRIO** is a specialized, web-based content generation workspace designed for startup founders, indie hackers, and digital creators. Born as a focused spin-off of the RIO distribution ecosystem, GRIO transforms a single topic, product idea, or milestone into **platform-native, authentic, zero-slop scripts and posts** tailored across 14 major social, video, and community networks.

### 1.2 Core Value Proposition
- **Authentic Tonology Over Generic AI Slop:** Traditional generic LLMs churn out buzzword-laden, formulaic copy that communities instantly recognize and reject. GRIO generates content tuned to the explicit unwritten etiquette and culture of each specific platform.
- **Account Safety & Anti-Ban Protections:** Automatically neutralizes overt self-promotion and spam markers that trigger bans or post removals on sensitive platforms like Reddit and Hacker News.
- **Format-Aware Multi-Channel Generation:** Simultaneously generates spoken video scripts (with hooks and visual direction), long-form community discussions, punchy micro-threads, and directory launch listings from a single prompt.

---

## 2. Problem Statement & Market Opportunity

| Problem | Industry Impact | The GRIO Solution |
| :--- | :--- | :--- |
| **"AI Slop" Fatigue** | Generic LLMs rely on predictable clichés (*"In today's fast-paced world"*, *"delve"*, *"game-changer"*), emoji spam, and formulaic hooks that degrade creator credibility. | Enforces strict anti-slop filters and platform-authentic storytelling structures. |
| **Severe Platform Heterogeneity** | A promotional style that succeeds on LinkedIn triggers instant downvotes, moderator removals, or account bans on Reddit or Hacker News. | Specialized ADK quality agents tailor tone, perspective, and link placement rules specifically per platform. |
| **Media Archetype Mismatch** | Video creators need spoken scripts with hook pacing and visual cues, while forum posters need vulnerability and markdown formatting. | Format-adaptive generation schema: video scripts receive dialogue + visual directions; forums receive narrative posts. |
| **Repurposing Inefficiency** | Creators spend hours manually translating a single insight across 5+ different platforms. | Single-topic input generates a cohesive, customized bundle across up to 14 platforms in seconds. |

---

## 3. User Personas & Target Audience

### 3.1 Persona A: The Bootstrapped SaaS Founder ("Alex")
- **Profile:** Solo technical founder or small SaaS team lead.
- **Pain Point:** Strong product development skills, but limited marketing bandwidth. Needs customer acquisition and community feedback without being branded as a spammer.
- **Goal:** Share authentic "building in public" milestones and educational problem breakdowns on Reddit, Hacker News, Indie Hackers, and X to drive organic traffic.

### 3.2 Persona B: The Digital Content Creator ("Sam")
- **Profile:** Creator running multi-channel distribution across YouTube, TikTok, Instagram, and LinkedIn.
- **Pain Point:** Struggles to script short-form videos while simultaneously maintaining professional long-form discussions and threads.
- **Goal:** Input a single trending idea and immediately receive structured video scripts (hook, visual cues, voiceover) alongside micro-threads and articles.

---

## 4. Scope & MVP Boundaries

```mermaid
flowchart TD
    subgraph InScope [In-Scope for MVP]
        A1[Google & GitHub OAuth]
        A2[Unified Topic Input + Angle + Audience]
        A3[14-Platform Multi-Selection with Toggles]
        A4[ADK Anti-Slop & Tonology Engine]
        A5[Progressive Card Workspace]
        A6[Inline Card Editing & AI Refinements]
        A7[1-Click Copy & Batch Markdown/TXT Export]
        A8[Persistent Campaign History]
    end

    subgraph OutOfScope [Explicitly Out-of-Scope (Post-MVP)]
        B1[Direct Social Media Publishing via APIs]
        B2[Thumbnail & Media Asset Rendering]
        B3[Multi-User Team Workspaces]
        B4[Native Mobile Apps iOS/Android]
        B5[Paid Paywalls & Subscription Billing]
    end
```

### 4.1 In-Scope Deliverables (MVP)
1. **Authentication:** Seamless user accounts via Google OAuth and GitHub OAuth.
2. **Campaign Configuration:**
   - Topic input (free text).
   - Target Audience context (optional/customizable).
   - Content Angle & Style selection (Story/Journey, Educational/How-To, Contrarian/Hot Take, Launch/Showcase, Analytical Breakdown).
3. **14 Supported Platforms with Granular Toggles:**
   - Multi-platform selector with dedicated options (e.g., Reddit Profile vs. Specific Subreddit; YouTube Shorts vs. Long-form; X Single Post vs. Thread).
4. **ADK Agent Quality Layer:** Specialized backend agents enforcing platform-native schemas, anti-slop rules, and community guidelines.
5. **Progressive Workspace:** Cards render asynchronously as each platform agent completes; full in-place text editing; AI quick actions; one-click copy; batch export.
6. **Campaign History:** Reopen, view, edit, and re-export past runs.
7. **Business Model:** 100% Free access during MVP.

### 4.2 Explicitly Out-of-Scope (Deferred to Future Releases)
- **OOS-01: Direct Social Media Publishing:** No direct OAuth scheduling or posting to social networks.
- **OOS-02: Media Rendering:** No image, audio, or video file generation.
- **OOS-03: Multi-User Collaboration:** Single-user account scope only.
- **OOS-04: Mobile Native Apps:** Responsive web application only.
- **OOS-05: Monetization & Paywalls:** Zero billing barriers during MVP.

---

## 5. Platform Matrix & Format Archetypes

GRIO categorizes its 14 supported channels into four distinct media archetypes:

| Platform | Format Archetype | Key Sub-Options & Parameters | Tonology & Etiquette Rules |
| :--- | :--- | :--- | :--- |
| **Reddit** | Community Discussion | **Toggle:** Personal Profile (`u/`) vs. Specific Subreddit (`r/` with input) | Strictly no sales links in body; vulnerable, experiential storytelling; conversational markdown. |
| **Hacker News** | Technical Forum | Standard Text Submission (`Show HN` or discussion) | Zero hyperbole, zero buzzwords; intellectually honest; analytical; no marketing fluff. |
| **Indie Hackers** | Founder Community | Founder Journey / Case Study | Transparent metrics, revenue/learnings focus, collaborative peer tone. |
| **Quora** | Knowledge Q&A | High-Authority Answer | Structured breakdown, direct answer first, credible examples. |
| **Medium** | Long-Form Article | Structured Essay / Publication Post | Engaging narrative title, section headers, in-depth thematic development. |
| **X (Twitter)** | Micro-Blogging | **Toggle:** Single Tweet vs. Multi-Tweet Thread | Punchy hooks, tight line breaks, high idea density, zero introductory fluff. |
| **Threads** | Conversational Micro-Post | **Toggle:** Single Post vs. Thread | Conversational, engaging question hooks, natural community dialogue. |
| **LinkedIn** | Professional Thought Leadership | Business Insight Post | Professional vulnerability, scannable line breaks, actionable business takeaway. |
| **Facebook** | Social Community Post | Community Group / Page Post | Relatable narrative, community-oriented question prompt. |
| **YouTube** | Spoken Video Script | **Toggle:** Shorts (<60s) vs. Long-Form Script | Structured sections: Hook (0-5s), Core Value, Visual Cues, Outro/CTA. |
| **TikTok** | Short-Form Video Script | Viral Short Video (<60s) | Fast-paced spoken voiceover, on-screen text callouts, B-roll / action prompts. |
| **Instagram** | Short-Form / Reel Script | Reel Script / Carousel Script | Hook caption, visual framing notes, dialogue, contextual hashtags. |
| **Product Hunt** | Launch Directory | Product Launch Copy | Punchy tagline (<60 chars), Maker first comment, problem-solution elevator pitch. |
| **BetaList** | Early-Stage Directory | Beta Submission Pitch | Concise elevator summary, core unique value proposition, call for early testers. |

---

## 6. Functional Requirements (FR)

### FR-01: Authentication & User Accounts
- **FR-01.1:** The system shall support one-click registration and login via Google OAuth 2.0.
- **FR-01.2:** The system shall support one-click registration and login via GitHub OAuth.
- **FR-01.3:** Unauthenticated users attempting to access the generation workspace or campaign history shall be redirected to the authentication screen.
- **FR-01.4:** User session state shall be maintained securely via encrypted session tokens.

### FR-02: Campaign Input Engine
- **FR-02.1:** The system shall provide a multi-line input field for the primary **Topic / Idea** (required, maximum 2,000 characters).
- **FR-02.2:** The system shall provide an optional **Target Audience** input field (free text, up to 250 characters).
- **FR-02.3:** The system shall provide a selector for **Content Angle / Style** with predefined options:
  - *Founder Story / Raw Journey*
  - *Educational Breakdown / How-To*
  - *Contrarian / Hot Take*
  - *Launch Announcement / Showcase*
  - *Analytical Case Study*
- **FR-02.4:** The system shall provide a multi-select interface for the 14 supported platforms, with "Select All" and "Deselect All" convenience actions.
- **FR-02.5:** Selecting specific platforms shall dynamically surface relevant sub-toggles:
  - *Reddit:* Toggle between Profile Post (`u/`) and Subreddit Post (`r/` with custom subreddit name input).
  - *X (Twitter) & Threads:* Toggle between Single Post and Thread.
  - *YouTube:* Toggle between YouTube Short (<60s) and Long-form Script.

### FR-03: ADK Agentic Generation Engine
- **FR-03.1:** When generation is triggered, the system shall spawn dedicated asynchronous platform agents for each selected platform.
- **FR-03.2:** Each agent shall apply platform-specific formatting schemas:
  - Video platforms shall generate structured blocks: Hook, Spoken Dialogue, Visual/B-Roll Cues, and Call-to-Action.
  - Community platforms shall generate native markdown with community etiquette constraints.
- **FR-03.3:** Each agent shall run an automated **Anti-Slop Audit** that strips banned clichés (*"delve"*, *"game changer"*, *"unleash"*, *"testament"*, *"in conclusion"*) and eliminates generic AI transitional markers.
- **FR-03.4:** Agents for Reddit and Hacker News shall enforce **Anti-Ban Guardrails**, removing overt promotional links from the main body and framing content around genuine peer lessons.

### FR-04: Progressive Workspace Interface
- **FR-04.1:** The system shall display platform cards progressively as each platform agent completes, rather than waiting for all platforms to finish.
- **FR-04.2:** Pending platforms shall render an animated skeleton loading card displaying the platform icon and name.
- **FR-04.3:** Each generated card shall render an in-place editable text area allowing the user to modify any portion of the output directly.
- **FR-04.4:** Each card shall display platform-specific metadata (e.g., character count, estimated reading/speaking duration).

### FR-05: In-Workspace AI Refinements
- **FR-05.1:** Each platform card shall feature dedicated quick-action AI buttons:
  - *"Punchier Hook":* Rewrites the initial 1-2 lines to maximize engagement without altering the body.
  - *"Make Shorter":* Condenses the text by ~30% while retaining core points.
  - *"Adjust Tone":* Allows toggling between *Casual*, *Authoritative*, and *Vulnerable*.
  - *"Regenerate":* Triggers a complete rewrite for that single platform card.
- **FR-05.2:** Refinement actions shall execute isolated to that specific card, without re-generating or disturbing other platform cards.

### FR-06: Export & Persistence
- **FR-06.1:** Each card shall include a **1-Click Copy** button that copies clean plain text or formatted Markdown to the user's clipboard.
- **FR-06.2:** The workspace shall include an **Export Campaign** button allowing users to download all generated platform scripts in a single `.md` or `.txt` file bundle.
- **FR-06.3:** The system shall automatically save the entire campaign (topic, settings, final edited scripts) to the user's account history.

### FR-07: Campaign History & Management
- **FR-07.1:** The system shall provide a dedicated **History** view listing all past campaigns with timestamp, topic title, and platform badges.
- **FR-07.2:** Clicking a historical campaign shall reload it fully into the workspace for inspection, modification, or re-copying.
- **FR-07.3:** Users shall have the ability to delete historical campaigns.

---

## 7. User Stories & Testable Acceptance Criteria

### US-01: Multi-Platform Generation from a Single Topic
> **As a** startup founder,  
> **I want to** submit a single product topic and pick 4 target platforms,  
> **So that** I get 4 tailored, platform-native scripts without rewriting them manually.

- **AC-01.1:** Given a valid topic and 4 selected platforms, when the user clicks "Generate", the system must initiate generation for all 4 platforms in parallel.
- **AC-01.2:** Cards must appear on the UI as each finishes; the user does not need to wait for the slowest platform before reading the fastest.
- **AC-01.3:** The YouTube output must contain visual directions and spoken dialogue; the Reddit output must be formatted as a discussion post without spam links.

### US-02: Isolated Card Refinement
> **As a** creator,  
> **I want to** click "Punchier Hook" on my X (Twitter) card,  
> **So that** only the X card improves without changing my already approved LinkedIn or Reddit posts.

- **AC-02.1:** Clicking "Punchier Hook" triggers an isolated agent request affecting only the active card.
- **AC-02.2:** The previous text is replaced with the enhanced hook within 5 seconds.
- **AC-02.3:** No other platform cards change state or reload.

### US-03: Zero-Slop Anti-Ban Compliance
> **As an** indie hacker,  
> **I want to** generate a Reddit post for `r/SaaS`,  
> **So that** the post adheres to community rules and does not get removed for self-promotion.

- **AC-03.1:** The generated script must not contain prohibited AI buzzwords (*"delve"*, *"game-changer"*, *"testament"*, etc.).
- **AC-03.2:** When target is Reddit `r/SaaS`, the script body must not embed sales call-to-actions, instead prompting genuine discussion or feedback.

---

## 8. Non-Functional Requirements (NFR)

| ID | Category | Requirement Standard | Verification Method |
| :--- | :--- | :--- | :--- |
| **NFR-01** | **Performance** | The first completed platform card shall appear on screen within 6 seconds of submission under normal network conditions. | Automated E2E latency benchmark. |
| **NFR-02** | **Availability** | Web client and backend APIs shall maintain 99.5% uptime during standard beta operation. | Synthetic uptime monitoring. |
| **NFR-03** | **Security & Auth** | All authentication exchanges shall follow OAuth 2.0 PKCE / standard protocols over HTTPS. User tokens and session cookies must be HttpOnly and SameSite. | Automated security scan and auth review. |
| **NFR-04** | **Data Integrity** | User edits to cards shall auto-save locally and sync with the database upon blur/change to prevent data loss. | Chaos test: disconnect network during edit and verify persistence. |
| **NFR-05** | **UI/UX Responsiveness** | Interface shall be fully operable across standard desktop viewports (1920x1080, 1440x900) and mobile screens (375px+). | Cross-device browser testing. |

---

## 9. ADK Guardrail & Tonology Principles

To enforce the "Zero AI Slop" guarantee, all backend ADK agents must adhere to the following stylistic axioms:

1. **Negative Word Dictionary:** Absolute ban on high-frequency LLM tokens: *"delve"*, *"dive deep"*, *"tapestry"*, *"testament"*, *"in an era where"*, *"game changer"*, *"unleash"*, *"paramount"*, *"moreover"*, *"furthermore"*.
2. **Structural Rhythm:** Prohibit monotonous sentence lengths. Alternate short, punchy statements with longer explanatory sentences.
3. **No Unprompted Metaphors:** Forbid artificial corporate storytelling metaphors (*"like a ship navigating stormy seas"*).
4. **Platform-Native Formatting:**
   - *Reddit/Hacker News:* Strict raw markdown, lowercase title casing where natural, zero self-aggrandizing claims.
   - *X/Threads:* Natural line breaks, concise sentences, no forced hashtag blocks at the end.
   - *Video (YouTube/TikTok/Reels):* Visual cues clearly demarcated in brackets (e.g., `[On-Screen Text: ... ]`, `[Visual: Quick zoom into dashboard]`), accompanied by conversational spoken voiceover.

---

## 10. Risks, Assumptions & Future Roadmap

### 10.1 Key Assumptions
- Users have defined ideas or milestones and want rapid, platform-authentic drafts rather than full automated publishing.
- Free MVP tier will validate core retention and quality metrics before introducing monetization or API publishing limits.

### 10.2 Technical & Product Risks
- **LLM Latency on Multi-Platform Requests:** Generating 14 platforms simultaneously could lead to timeouts if unmanaged.  
  *Mitigation:* Asynchronous worker pool and progressive streaming card architecture.
- **Platform Etiquette Shifts:** Subreddit rules and social algorithms evolve.  
  *Mitigation:* ADK agent system prompts and rule matrices must be easily configurable via centralized prompt templates.

### 10.3 Post-MVP Roadmap (Future Phases)
- **Phase 2 (Monetization & Usage Tiers):** Tiered credit allocations for heavy creators and agency plans.
- **Phase 3 (Direct Publishing & Scheduling):** Direct OAuth connections for automatic scheduling to X, LinkedIn, YouTube, and Threads.
- **Phase 4 (AI Brand & Product Kit):** Persistent product repository (URL ingestion, brand voice analyzer, positioning docs) that pre-loads context into every prompt.
