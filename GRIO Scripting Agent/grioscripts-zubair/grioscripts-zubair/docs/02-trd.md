# Technical Requirements Document (TRD)

# Product Name: GRIO (Platform-Native Anti-Slop Content Engine)

**Document Version:** 1.0.0  
**Status:** Approved (Phase 2 Baseline)  
**Date:** October 13, 2026  
**Document Owner:** Senior Product Management & Technical Architecture  
**Target Delivery Phase:** MVP (Phase 1)

---

## Table of Contents
1. [Document Purpose & System Scope](#1-document-purpose--system-scope)
2. [Technology Stack & System Topology](#2-technology-stack--system-topology)
3. [End-to-End System Architecture](#3-end-to-end-system-architecture)
4. [Database Architecture & Prisma Schema](#4-database-architecture--prisma-schema)
5. [Real-Time Streaming Protocol (SSE & Bridge)](#5-real-time-streaming-protocol-sse--bridge)
6. [Python Google ADK Agent Pipeline & Anti-Slop Engine](#6-python-google-adk-agent-pipeline--anti-slop-engine)
7. [API Route Specifications](#7-api-route-specifications)
8. [Security, Authentication & Multitenancy](#8-security-authentication--multitenancy)
9. [Performance, Reliability & Observability](#9-performance-reliability--observability)
10. [Automated Testing Strategy](#10-automated-testing-strategy)
11. [Technical Risks & Mitigations](#11-technical-risks--mitigations)

---

## 1. Document Purpose & System Scope

### 1.1 Purpose
This Technical Requirements Document (TRD) defines the engineering architecture, data models, communication protocols, agent runtime pipelines, and API contracts for **GRIO**. It translates the functional requirements established in [`docs/01-prd.md`](file:///e:/GRIOSCRIPT/docs/01-prd.md) into concrete, implementation-ready technical specifications.

### 1.2 System Scope & Operational Model
- **Standalone MVP Execution:** GRIO operates as an entirely self-sufficient web application. It requires zero active dependencies on RIO to authenticate users, manage databases, orchestrate AI agents, or export content.
- **Future Ecosystem Interoperability:** By standardizing on Next.js 14, Prisma ORM, PostgreSQL, and Python Google ADK, GRIO’s schema and agent routines can merge into RIO seamlessly with zero rewrite overhead.

---

## 2. Technology Stack & System Topology

| Tier | Component | Selection | Rationale |
| :--- | :--- | :--- | :--- |
| **Frontend UI** | Framework | **Next.js 14 (App Router) + React 18** | High-performance React server/client components with native streaming support. |
| **Styling** | UI Library | **Tailwind CSS + Lucide React** | Rapid design token consistency, dark-mode ready, zero runtime overhead. |
| **Backend API** | Server Runtime | **Next.js Route Handlers (Node.js runtime)** | Native Server-Sent Events (SSE) support, Zod schema validation, unified TypeScript types. |
| **Database** | Database Engine | **PostgreSQL (v15+)** | ACID compliance, JSONB document fields, future compatibility with RIO `pgvector`. |
| **ORM** | Database Client | **Prisma ORM (v5+)** | Type-safe queries, migration automation, shared schema models with RIO. |
| **Authentication** | Auth Provider | **NextAuth.js (Auth.js v5)** | Native OAuth 2.0 PKCE providers (Google & GitHub), secure JWT/HttpOnly session cookies. |
| **Agent Engine** | Multi-Agent Runtime | **Python (3.11+) + Google ADK** | Official Google Agent Development Kit for multi-agent loops, tonology enforcement, and guardrails. |
| **Process Bridge** | Inter-Process Comm | **`child_process.spawn` (stdio NDJSON)** | High-throughput, non-blocking asynchronous stream from Python `asyncio` to Node.js SSE. |
| **Data Validation** | Schema Enforcers | **Zod (Node.js) & Pydantic v2 (Python)** | End-to-end type safety across both language boundaries. |

---

## 3. End-to-End System Architecture

```mermaid
flowchart TD
    subgraph ClientLayer [Client Tier: Browser]
        UI[GRIO React 18 Web Client]
    end

    subgraph ServerLayer [Application Tier: Next.js Node.js Runtime]
        Auth[NextAuth Handler /api/auth]
        GenRoute[Generation Route POST /api/campaigns/generate]
        CardRoute[Card Refine Route POST /api/cards/id/refine]
        HistoryRoute[History Controller GET /api/campaigns]
        Bridge[Node-to-Python Bridge child_process.spawn]
    end

    subgraph DataLayer [Data Tier: PostgreSQL]
        DB[(Prisma PostgreSQL)]
    end

    subgraph AgentLayer [Agentic AI Tier: Python Google ADK]
        Orchestrator[grio_orchestrator.py asyncio loop]
        AgentPool[14 Platform-Native ADK Agents]
        DeSlop[deslop.py Anti-Buzzword Filter]
        Policy[policy.py Platform Rules & Anti-Ban]
        Critic[critic.py Skeptic Persona Reviewer]
    end

    UI -->|OAuth Login| Auth
    UI -->|Start Generation SSE| GenRoute
    UI -->|Fetch Past Campaigns| HistoryRoute
    UI -->|Refine Single Card| CardRoute

    GenRoute -->|Create Campaign Record| DB
    GenRoute -->|Pipe JSON via stdin| Bridge
    CardRoute -->|Update Card Edit| DB
    HistoryRoute -->|Scoped User Queries| DB

    Bridge -->|Async Execution| Orchestrator
    Orchestrator --> AgentPool
    AgentPool --> DeSlop
    DeSlop --> Policy
    Policy --> Critic
    Critic -->|NDJSON line on stdout| Bridge
    Bridge -->|Persist Card| DB
    Bridge -->|SSE Chunk card_ready| GenRoute
    GenRoute -->|Stream Card to UI| UI
```

---

## 4. Database Architecture & Prisma Schema

The schema lives in `prisma/schema.prisma`. It functions completely standalone while providing foreign keys ready to connect to RIO's `ProductPersona` whenever desired.

```prisma
datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

generator client {
  provider = "prisma-client-js"
}

// ==========================================
// User & Authentication Models
// ==========================================

model User {
  id            String         @id @default(uuid())
  email         String?        @unique
  name          String?
  image         String?
  accounts      Account[]
  sessions      Session[]
  campaigns     Campaign[]
  createdAt     DateTime       @default(now())
  updatedAt     DateTime       @updatedAt

  @@index([email])
}

model Account {
  id                String   @id @default(uuid())
  userId            String
  user              User     @relation(fields: [userId], references: [id], onDelete: Cascade)
  type              String
  provider          String   // "google", "github"
  providerAccountId String
  refresh_token     String?  @db.Text
  access_token      String?  @db.Text
  expires_at        Int?
  token_type        String?
  scope             String?
  id_token          String?  @db.Text
  session_state     String?

  @@unique([provider, providerAccountId])
  @@index([userId])
}

model Session {
  id           String   @id @default(uuid())
  sessionToken String   @unique
  userId       String
  user         User     @relation(fields: [userId], references: [id], onDelete: Cascade)
  expires      DateTime

  @@index([userId])
}

// ==========================================
// GRIO Campaign & Script Workspace Models
// ==========================================

enum CampaignStatus {
  GENERATING
  COMPLETED
  PARTIALLY_FAILED
  FAILED
}

enum AuditStatus {
  PASSED
  WARN
  REMEDIATED
}

model Campaign {
  id             String          @id @default(uuid())
  userId         String
  user           User            @relation(fields: [userId], references: [id], onDelete: Cascade)
  personaId      String?         // Reserved for future RIO ProductPersona linking
  topic          String          @db.Text
  targetAudience String?         @db.VarChar(255)
  angleStyle     String          @db.VarChar(50) // "founder_story", "educational", etc.
  status         CampaignStatus  @default(GENERATING)
  cards          CampaignCard[]
  createdAt      DateTime        @default(now())
  updatedAt      DateTime        @updatedAt

  @@index([userId])
  @@index([createdAt])
}

model CampaignCard {
  id             String         @id @default(uuid())
  campaignId     String
  campaign       Campaign       @relation(fields: [campaignId], references: [id], onDelete: Cascade)
  platform       String         @db.VarChar(50) // "reddit", "x", "youtube", etc.
  formatType     String         @db.VarChar(50) // "video_script", "thread", "narrative"
  subOptions     Json?          // e.g. { "isThread": true, "subreddit": "r/SaaS" }
  contentRaw     String         @db.Text        // Immutable original AI output
  contentEdited  String         @db.Text        // Mutable user-editable text
  auditStatus    AuditStatus    @default(PASSED)
  auditLogs      String?        @db.Text        // Trace of scrubbed words or rule fixes
  charCount      Int            @default(0)
  createdAt      DateTime       @default(now())
  updatedAt      DateTime       @updatedAt

  @@unique([campaignId, platform])
  @@index([campaignId])
}
```

---

## 5. Real-Time Streaming Protocol (SSE & Bridge)

### 5.1 Server-Sent Events (SSE) Interface
The frontend initiates generation via standard HTTP POST expecting an event-stream response:
- **Endpoint:** `POST /api/campaigns/generate`
- **Request Headers:** `Content-Type: application/json`
- **Response Headers:**
  - `Content-Type: text/event-stream`
  - `Cache-Control: no-cache, no-transform`
  - `Connection: keep-alive`

#### Event Payload Definitions:
1. **`init` Event:** Signals job acceptance and returns the database identifier.
   ```json
   event: init
   data: {"campaignId": "9b1deb4d-3b7d-4bad-9bdd-2b0d7b3dcb6d", "expectedCards": 4}
   ```
2. **`card_ready` Event:** Dispatched immediately when an individual platform finishes and passes audit.
   ```json
   event: card_ready
   data: {
     "cardId": "4e72c81d-b631-412e-a570-3d7f991f89bb",
     "platform": "reddit",
     "formatType": "narrative",
     "content": "# Bootstrapping to $10k MRR: What nobody warns you about...",
     "auditStatus": "PASSED",
     "charCount": 1420
   }
   ```
3. **`card_error` Event:** Dispatched if a single platform times out or fails, without aborting other platforms.
   ```json
   event: card_error
   data: {"platform": "youtube", "error": "InferenceTimeout", "retryable": true}
   ```
4. **`complete` Event:** Dispatched after all selected platform agents have concluded.
   ```json
   event: complete
   data: {"status": "COMPLETED", "cardsDelivered": 4}
   ```

### 5.2 Node-to-Python Bridge Protocol
The Next.js route handler communicates with Python via standard I/O:
1. **Invocation:** Spawns `python src/agents/grio_orchestrator.py` via `child_process.spawn`.
2. **Input (`stdin`):** Next.js serializes the validated Zod input as a single-line JSON string:
   ```json
   {"topic":"Bootstrapping SaaS","angle":"founder_story","audience":"Devs","platforms":[{"platform":"reddit","subOptions":{"target":"r/SaaS"}},{"platform":"x","subOptions":{"isThread":true}}]}
   ```
3. **Output (`stdout`):** Python flushes **Newline-Delimited JSON (NDJSON)** to stdout. Each line corresponds to one completed card:
   ```json
   {"type":"card","platform":"x","formatType":"thread","content":"1/6 Here is how...","auditStatus":"PASSED","charCount":650}
   ```
4. **Diagnostics (`stderr`):** Internal debug traces and agent logs are routed to `stderr` to avoid corrupting `stdout` NDJSON parsing.

---

## 6. Python Google ADK Agent Pipeline & Anti-Slop Engine

```mermaid
flowchart LR
    A[Raw Topic & Sub-Options] --> B[Google ADK Drafter Agent]
    B --> C[Stage 1: deslop.py Lexical Filter]
    C --> D[Stage 2: policy.py Community Guardian]
    D --> E[Stage 3: critic.py Skeptic Persona]
    E -->|Approved Output| F[Pydantic v2 Schema Serializer]
    E -->|Rejection Loop < 2 retries| B
```

### 6.1 Agent Execution Cycle
The agent pipeline runs asynchronously using Python’s `asyncio.gather()`, running all selected platform jobs concurrently.

### 6.2 3-Stage Quality & Anti-Slop Engine
1. **Stage 1: Lexical Deslop (`deslop.py`)**
   - **Negative Word Filter:** RegEx-based scan eliminating corporate and LLM filler words:
     `r"\b(delve|tapestry|testament|beacon|game-changer|revolutionize|unleash|paramount|moreover|furthermore|pivotal|synergy)\b"`
   - **Punctuation Normalizer:** Replaces em-dashes (`—` or `--`) with natural commas, periods, or standard hyphens.
2. **Stage 2: Platform Policy & Anti-Ban Filter (`policy.py`)**
   - **Reddit / Hacker News:** Validates that URLs are stripped from the main body. If promotional links are detected, converts them into conversational discussion prompts (*"Happy to share the repo if anyone is curious"*).
   - **X / Threads:** Enforces 280-character maximum per tweet block in threads and strips hashtag spam.
3. **Stage 3: Cynical Critic (`critic.py`)**
   - Evaluates the draft through the persona of a skeptical, battle-tested community member.
   - Rejects drafts that sound sales-driven, preachy, or formulaic, requesting an immediate re-draft with higher vulnerability and realism.

---

## 7. API Route Specifications

| ID | Method | Route | Payload / Query | Response | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **API-01** | `POST` | `/api/campaigns/generate` | `{ topic: string, angleStyle: string, targetAudience?: string, platforms: PlatformConfig[] }` | `200 (text/event-stream)` | Initiates parallel generation and streams cards via SSE. Requires active session. |
| **API-02** | `GET` | `/api/campaigns` | `?page=1&limit=20` | `200 { campaigns: CampaignSummary[], total: number }` | Returns paginated list of historical campaigns for authenticated user. |
| **API-03** | `GET` | `/api/campaigns/[id]` | `params.id` | `200 { campaign: CampaignWithCards }` | Returns single campaign with all card states. Scoped to authenticated user. |
| **API-04** | `DELETE`| `/api/campaigns/[id]` | `params.id` | `200 { success: true }` | Deletes campaign and cascades deletion to cards. |
| **API-05** | `PUT` | `/api/cards/[id]` | `{ contentEdited: string }` | `200 { card: CampaignCard }` | Updates edited text and recalculates character counts. |
| **API-06** | `POST` | `/api/cards/[id]/refine` | `{ action: "punchier_hook" \| "shorter" \| "casual" \| "regenerate" }` | `200 { card: CampaignCard }` | Executes isolated ADK refinement for that specific card. |
| **API-07** | `GET` | `/api/campaigns/[id]/export` | `?format=md \| txt` | `200 (Attachment download)` | Bundles all campaign cards into a single formatted Markdown or text file. |

---

## 8. Security, Authentication & Multitenancy

### 8.1 Authentication Architecture
- **OAuth Providers:** Google OAuth 2.0 and GitHub OAuth configured via NextAuth.js.
- **Session Handling:** Stateless, signed JWT session cookies transmitted exclusively with `HttpOnly`, `Secure`, and `SameSite=Lax` flags.
- **CSRF Protection:** NextAuth built-in anti-forgery tokens for all state-mutating requests.

### 8.2 Strict Multitenant Data Isolation (Invariants)
1. **Tenant Scoping:** Every Prisma read, update, or delete query MUST filter against `session.user.id`:
   ```typescript
   const campaign = await prisma.campaign.findFirst({
     where: { id: campaignId, userId: session.user.id }
   });
   if (!campaign) throw new NotFoundError();
   ```
2. **Card Access Verification:** Updating or refining a card via `/api/cards/[id]` must join through the parent `Campaign` to ensure `campaign.userId === session.user.id`, preventing Insecure Direct Object References (IDOR).

### 8.3 Input Sanitization & Prompt Injection Hardening
- **Payload Boundaries:** Zod validates that `topic` is $\le 2,000$ characters and `targetAudience` is $\le 250$ characters.
- **Prompt Isolation:** In Python, user inputs are strictly passed to Google ADK models inside structured Pydantic variable slots rather than raw string concatenations, neutralizing prompt jailbreaks.

---

## 9. Performance, Reliability & Observability

### 9.1 Performance Targets
- **Time-to-First-Card:** $< 6.0$ seconds for micro-text cards (X, Threads) on a standard broadband connection.
- **Full Campaign Delivery:** $< 25.0$ seconds for complete 14-platform generation.
- **Database Query Latency:** $p95 < 50$ms for campaign history retrieval.

### 9.2 Fault Tolerance & Graceful Degradation
- **Per-Card Isolation:** An error in one platform's agent (e.g., YouTube prompt failure) emits `card_error` over SSE without terminating or blocking other agents.
- **Frontend Draft Protection:** The client saves card edits to `localStorage` keyed by `cardId` on keystroke, synchronizing with the database via debounced `PUT /api/cards/[id]` calls.

### 9.3 Logging & Telemetry
- All Node.js API errors logged with structured JSON (`timestamp`, `route`, `userId`, `errorCode`).
- Python ADK agent metrics logged to `stderr` with execution time and token consumption per platform.

---

## 10. Automated Testing Strategy

Following RIO's testing standards, GRIO enforces automated verification across three tiers:

1. **Unit & Validation Tests (Jest / Vitest):**
   - Zod input validation schemas for all API payloads.
   - Python unit tests for `deslop.py` ensuring 100% negative word scrubbing.
2. **API & Bridge Integration Tests (Node.js Test Runner):**
   - Mocked Python process tests verifying SSE event emissions (`init`, `card_ready`, `complete`).
   - Multitenant isolation tests verifying that User B cannot query or mutate User A's cards.
3. **End-to-End Workflow Tests (Playwright):**
   - Complete browser flow: Login -> Submit Topic -> Verify progressive card rendering -> In-place text edit -> Copy to clipboard -> Export file download.

---

## 11. Technical Risks & Mitigations

| Technical Risk | Impact | Mitigation Strategy |
| :--- | :--- | :--- |
| **Simultaneous 14-Agent Load** | High CPU/Memory spike during concurrent Python agent runs. | Limit `asyncio` concurrency with `asyncio.Semaphore(6)` to process cards in waves. |
| **SSE Connection Drops** | Client loses in-flight cards if Wi-Fi drops mid-generation. | Backend persists each card in PostgreSQL immediately upon generation; client auto-refetches via `GET /api/campaigns/[id]` on reconnect. |
| **LLM Hallucinations / Slop Leakage** | New corporate clichés slip through the negative dictionary. | Continuous expansion of `deslop.py` regex lists and iterative tuning of the `critic.py` persona. |
