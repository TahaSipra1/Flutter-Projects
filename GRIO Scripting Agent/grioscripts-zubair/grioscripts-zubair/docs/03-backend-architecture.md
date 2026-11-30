# Backend Architecture Document

# Product Name: GRIO (Platform-Native Anti-Slop Content Engine)

**Document Version:** 1.0.0  
**Status:** Approved (Phase 3 Baseline)  
**Date:** October 13, 2026  
**Document Owner:** Senior Product Management & Technical Architecture  
**Target Delivery Phase:** MVP (Phase 1)

---

## Table of Contents
1. [Architectural Overview & Core Principles](#1-architectural-overview--core-principles)
2. [Component Topology & Directory Layout](#2-component-topology--directory-layout)
3. [Request-Response Lifecycle & Streaming Sequences](#3-request-response-lifecycle--streaming-sequences)
4. [Node-to-Python stdio Bridge Architecture](#4-node-to-python-stdio-bridge-architecture)
5. [Standalone Python Agent Engine Architecture](#5-standalone-python-agent-engine-architecture)
6. [Database Access Layer & Multitenant Invariants](#6-database-access-layer--multitenant-invariants)
7. [Error Handling, Retries & Failure Recovery](#7-error-handling-retries--failure-recovery)
8. [Logging, Monitoring & Security Boundaries](#8-logging-monitoring--security-boundaries)

---

## 1. Architectural Overview & Core Principles

### 1.1 Architectural Model
GRIO employs a **Decoupled Modular Architecture** composed of two distinct operational tiers:
1. **Next.js 14 API Layer (Node.js Runtime):** Manages user authentication, request parsing and validation (Zod), relational data persistence (Prisma ORM), and client-facing Server-Sent Events (SSE) streaming.
2. **Standalone Python Agent Engine (`agents/` directory):** An isolated, high-performance agent runtime utilizing Python’s `asyncio` loop, an OpenAI-compatible API client, and a 3-stage anti-slop quality pipeline (`deslop.py`, `policy.py`, `critic.py`).

```text
┌────────────────────────────────────────────────────────┐
│               GRIO Frontend Client (React 18)          │
└───────────────────────────┬────────────────────────────┘
                            │ HTTPS / Server-Sent Events (SSE)
                            ▼
┌────────────────────────────────────────────────────────┐
│             Next.js 14 Modular API Layer               │
│                                                        │
│  [ /api/auth ]      [ /api/campaigns ]   [ /api/cards ]│
│         │                   │                   │      │
│         │ (Prisma ORM)      │ (stdio Bridge)    │      │
│         ▼                   ▼                   ▼      │
│   ┌───────────┐    ┌─────────────────────────────────┐ │
│   │PostgreSQL │    │ src/lib/bridge.ts (Spawn Manager)││
│   └───────────┘    └────────────────┬────────────────┘ │
└─────────────────────────────────────┼──────────────────┘
                                      │ stdin (JSON) / stdout (NDJSON)
                                      ▼
┌────────────────────────────────────────────────────────┐
│            Standalone Python Agent Engine              │
│                    (agents/ directory)                 │
│                                                        │
│     orchestrator.py (asyncio loop, Semaphore=6)        │
│                           │                            │
│     ┌─────────────────────┼─────────────────────┐      │
│     ▼                     ▼                     ▼      │
│ [14 Platform Agents] [3-Stage De-Slop] [OpenAI-Compat] │
│ (Reddit, X, YT...)   (deslop/policy/critic)  (LLM Client) │
└────────────────────────────────────────────────────────┘
```

### 1.2 Core Architectural Principles
- **Total Directory Decoupling:** The Python agent engine resides in a dedicated `agents/` root directory with its own dependencies, isolating Python virtualenvs from `node_modules`.
- **Zero-Blocking Progressive Streaming:** Generation requests stream platform cards asynchronously via Server-Sent Events (SSE) to the browser the moment each agent finishes.
- **Provider Agnostic (OpenAI-Compatible):** All LLM inference calls route through an OpenAI-compatible interface, enabling instant switching between OpenAI (GPT-4o), Google Gemini, OpenRouter, or Groq via environment variables.
- **Immediate Data Persistence:** Completed cards are persisted to PostgreSQL *before* being emitted over SSE, eliminating data loss from network dropouts.
- **Isolated Card Refinements:** Single-card modifications (*"Punchier Hook"*, *"Make Shorter"*) execute via a lightweight single-shot script (`refine.py`), avoiding full orchestrator overhead.

---

## 2. Component Topology & Directory Layout

```text
e:/GRIOSCRIPT/
├── package.json                   # Node.js dependencies
├── tsconfig.json
├── prisma/
│   └── schema.prisma              # Prisma Schema (User, Campaign, CampaignCard)
├── src/
│   ├── app/
│   │   └── api/
│   │       ├── auth/[...nextauth]/route.ts  # NextAuth OAuth handlers
│   │       ├── campaigns/
│   │       │   ├── route.ts                 # GET history (paginated)
│   │       │   ├── generate/route.ts        # POST SSE generation stream
│   │       │   └── [id]/
│   │       │       ├── route.ts             # GET single campaign, DELETE
│   │       │       └── export/route.ts      # GET .md / .txt file download
│   │       └── cards/
│   │           └── [id]/
│   │               ├── route.ts             # PUT in-line card edits
│   │               └── refine/route.ts      # POST single-card AI refinement
│   └── lib/
│       ├── prisma.ts              # Prisma client singleton
│       ├── auth.ts                # Session resolution & tenant verification
│       └── bridge.ts              # Process spawn manager (stdio NDJSON streaming)
└── agents/                        # STANDALONE PYTHON AGENT ENGINE
    ├── requirements.txt           # Python dependencies (openai, pydantic)
    ├── pyproject.toml
    ├── orchestrator.py            # CLI entrypoint for multi-platform generation
    ├── refine.py                  # CLI entrypoint for single-card fast refinement
    ├── config.py                  # OpenAI-compatible client configuration
    ├── schemas.py                 # Pydantic v2 schemas
    ├── core/
    │   ├── base_agent.py          # Abstract base platform generator class
    │   ├── deslop.py              # Anti-buzzword regex & punctuation normalizer
    │   ├── policy.py              # Platform-specific rules & link guardrails
    │   └── critic.py              # Cynical reviewer agent pass
    └── platforms/                 # 14 Platform-specific generators
        ├── reddit.py
        ├── x.py
        ├── youtube.py
        ├── tiktok.py
        ├── instagram.py
        ├── hacker_news.py
        ├── indie_hackers.py
        ├── linkedin.py
        ├── threads.py
        ├── quora.py
        ├── medium.py
        ├── facebook.py
        ├── product_hunt.py
        └── betalist.py
```

---

## 3. Request-Response Lifecycle & Streaming Sequences

### 3.1 Multi-Platform Campaign Generation (SSE Lifecycle)

```mermaid
sequenceDiagram
    autonumber
    actor Client as Web Browser
    participant API as POST /api/campaigns/generate
    participant DB as PostgreSQL (Prisma)
    participant Bridge as src/lib/bridge.ts
    participant Python as agents/orchestrator.py
    participant LLM as OpenAI-Compatible API

    Client->>API: POST /api/campaigns/generate (SSE Request)
    API->>API: Validate session & parse input with Zod
    API->>DB: INSERT Campaign (status: "GENERATING")
    API-->>Client: SSE Event: init { campaignId, expectedCards }
    
    API->>Bridge: spawnBridge(payload)
    Bridge->>Python: Spawns process, pipes JSON to stdin
    
    Note over Python: asyncio creates agent tasks<br/>Semaphore(6) limits parallel LLM calls
    
    loop Each Completed Platform
        Python->>LLM: Prompt with platform rules & anti-slop guidelines
        LLM-->>Python: Raw content
        Python->>Python: deslop.py -> policy.py -> critic.py
        Python->>Bridge: Emits line to stdout: {"type":"card", "platform":"x", ...}
        Bridge->>DB: INSERT / UPDATE CampaignCard
        Bridge-->>API: onCardCallback(card)
        API-->>Client: SSE Event: card_ready { platform, content, cardId }
    end

    Python->>Bridge: Process exits with code 0
    Bridge->>DB: UPDATE Campaign (status: "COMPLETED")
    API-->>Client: SSE Event: complete { status: "COMPLETED" }
    API-->>Client: Closes SSE connection
```

### 3.2 Single-Card Targeted Refinement Lifecycle

```mermaid
sequenceDiagram
    autonumber
    actor Client as Web Browser
    participant API as POST /api/cards/[id]/refine
    participant DB as PostgreSQL (Prisma)
    participant Bridge as src/lib/bridge.ts
    participant RefinePy as agents/refine.py
    participant LLM as OpenAI-Compatible API

    Client->>API: POST /api/cards/[id]/refine { action: "punchier_hook" }
    API->>DB: Fetch Card & verify ownership (campaign.userId === user.id)
    API->>Bridge: spawnRefineBridge({ platform, action, contentEdited })
    Bridge->>RefinePy: Spawns python agents/refine.py with stdin JSON
    RefinePy->>LLM: Targeted prompt (rewrite hook only)
    LLM-->>RefinePy: Enhanced hook
    RefinePy->>RefinePy: deslop.py check
    RefinePy->>Bridge: Emits JSON { contentEdited, auditStatus } to stdout
    Bridge->>DB: UPDATE CampaignCard (contentEdited)
    Bridge-->>API: Return updated card
    API-->>Client: 200 OK { card: CampaignCard }
```

---

## 4. Node-to-Python stdio Bridge Architecture

The bridge implementation (`src/lib/bridge.ts`) controls inter-process communication:

### 4.1 Process Spawning & Environment Isolation
```typescript
import { spawn } from 'child_process';
import path from 'path';

export interface BridgeInput {
  topic: string;
  angleStyle: string;
  targetAudience?: string;
  platforms: Array<{
    platform: string;
    subOptions?: Record<string, any>;
  }>;
}

export function runAgentOrchestrator(
  input: BridgeInput,
  onCard: (card: any) => Promise<void>,
  onError: (err: any) => void
): Promise<void> {
  return new Promise((resolve, reject) => {
    const pythonScript = path.join(process.cwd(), 'agents', 'orchestrator.py');
    const child = spawn('python', [pythonScript], {
      env: {
        ...process.env,
        PYTHONUNBUFFERED: '1',
      },
      stdio: ['pipe', 'pipe', 'pipe'],
    });

    let buffer = '';

    // Pipe validated JSON to stdin
    child.stdin.write(JSON.stringify(input));
    child.stdin.end();

    // Read NDJSON stream from stdout
    child.stdout.on('data', async (chunk: Buffer) => {
      buffer += chunk.toString();
      const lines = buffer.split('\n');
      buffer = lines.pop() || ''; // Retain incomplete chunk

      for (const line of lines) {
        if (!line.trim()) continue;
        try {
          const parsed = JSON.parse(line);
          if (parsed.type === 'card') {
            await onCard(parsed);
          } else if (parsed.type === 'card_error') {
            onError(parsed);
          }
        } catch (e) {
          console.error('Failed to parse NDJSON line:', line, e);
        }
      }
    });

    // Capture diagnostic stderr
    child.stderr.on('data', (data) => {
      console.warn(`[Python Agent Trace]: ${data.toString()}`);
    });

    // Enforce 60-second execution hard cap
    const timeout = setTimeout(() => {
      child.kill('SIGTERM');
      setTimeout(() => child.kill('SIGKILL'), 2000);
      reject(new Error('Agent orchestrator exceeded 60s execution limit'));
    }, 60000);

    child.on('close', (code) => {
      clearTimeout(timeout);
      if (code === 0) resolve();
      else reject(new Error(`Orchestrator exited with code ${code}`));
    });
  });
}
```

---

## 5. Standalone Python Agent Engine Architecture

### 5.1 OpenAI-Compatible Configuration (`agents/config.py`)
```python
import os
from openai import AsyncOpenAI

OPENAI_API_KEY = os.getenv("OPENAI_API_KEY", "dummy-key")
OPENAI_BASE_URL = os.getenv("OPENAI_BASE_URL", "https://api.openai.com/v1")
MODEL_NAME = os.getenv("MODEL_NAME", "gpt-4o")

def get_client() -> AsyncOpenAI:
    return AsyncOpenAI(
        api_key=OPENAI_API_KEY,
        base_url=OPENAI_BASE_URL,
        timeout=30.0,
        max_retries=2
    )
```

### 5.2 Concurrency & Orchestration Loop (`agents/orchestrator.py`)
```python
import sys
import json
import asyncio
from config import get_client, MODEL_NAME
from schemas import CampaignInput, CardResult
from platforms import get_platform_agent

CONCURRENCY_LIMIT = 6

async def process_platform(semaphore: asyncio.Semaphore, client, input_data, platform_cfg):
    async with semaphore:
        platform_name = platform_cfg["platform"]
        agent = get_platform_agent(platform_name)
        try:
            result: CardResult = await agent.generate(client, input_data, platform_cfg.get("subOptions", {}))
            output_payload = {
                "type": "card",
                "platform": platform_name,
                "formatType": result.format_type,
                "content": result.content,
                "auditStatus": result.audit_status,
                "charCount": len(result.content)
            }
            sys.stdout.write(json.dumps(output_payload) + "\n")
            sys.stdout.flush()
        except Exception as e:
            err_payload = {
                "type": "card_error",
                "platform": platform_name,
                "error": str(e)
            }
            sys.stdout.write(json.dumps(err_payload) + "\n")
            sys.stdout.flush()

async def main():
    raw_input = sys.stdin.read()
    if not raw_input:
        return
    data = json.loads(raw_input)
    client = get_client()
    semaphore = asyncio.Semaphore(CONCURRENCY_LIMIT)

    tasks = [
        process_platform(semaphore, client, data, p)
        for p in data.get("platforms", [])
    ]
    await asyncio.gather(*tasks)

if __name__ == "__main__":
    asyncio.run(main())
```

### 5.3 3-Stage Quality & Anti-Slop Safeguards
- **Stage 1 (`deslop.py`):** Regex scanner scrubbing high-frequency corporate buzzwords (*delve, tapestry, testament, beacon, game-changer, revolutionize, unleash, paramount*) and converting robotic em-dashes (`—`) into standard punctuation.
- **Stage 2 (`policy.py`):** Enforces channel-specific platform rules (e.g., stripping sales URLs and promotional CTAs on Reddit and Hacker News).
- **Stage 3 (`critic.py`):** Fast secondary verification pass ensuring the script reads like a human post rather than a synthetic brochure.

---

## 6. Database Access Layer & Multitenant Invariants

### 6.1 Database Connection Management (`src/lib/prisma.ts`)
```typescript
import { PrismaClient } from '@prisma/client';

const globalForPrisma = globalThis as unknown as { prisma: PrismaClient };

export const prisma =
  globalForPrisma.prisma ||
  new PrismaClient({
    log: process.env.NODE_ENV === 'development' ? ['query', 'error', 'warn'] : ['error'],
  });

if (process.env.NODE_ENV !== 'production') globalForPrisma.prisma = prisma;
```

### 6.2 Mandatory Multitenant Scoping Invariants
1. **Campaign Isolation:** Every read, update, or deletion query MUST include `userId: session.user.id`.
2. **Card Mutation Verification:** Direct card modifications (`PUT /api/cards/[id]`) must verify that the card belongs to a campaign owned by the authenticated user:
   ```typescript
   const card = await prisma.campaignCard.findFirst({
     where: {
       id: cardId,
       campaign: { userId: session.user.id }
     }
   });
   if (!card) throw new UnauthorizedError("Card not found or access denied");
   ```
3. **Idempotent Card Upserts:** When receiving completed platform events from the bridge, the database layer executes `prisma.campaignCard.upsert` with the unique compound key `[campaignId, platform]`.

---

## 7. Error Handling, Retries & Failure Recovery

| Failure Scenario | Component Handling | Client / User Experience |
| :--- | :--- | :--- |
| **Individual Agent Timeout** | Agent retries up to 2 times via `AsyncOpenAI`. If still failing, emits `card_error`. | Failing card renders an error badge with a "Retry Card" button. Other cards display normally. |
| **Python Process Crash** | Bridge detects non-zero exit code or `SIGSEGV`; updates `Campaign.status = PARTIALLY_FAILED`. | UI displays all cards that completed prior to crash. Allows user to rerun remaining platforms. |
| **Network Disconnect Mid-Stream** | Next.js SSE connection terminates. Node bridge continues background execution and database writes. | Completed cards are safely stored in PostgreSQL; user sees full results upon reopening the campaign. |
| **Rate Limit (HTTP 429)** | AsyncOpenAI client transparently manages exponential backoff with jitter. | Generation experiences slight latency (~1-3s) without failing. |

---

## 8. Logging, Monitoring & Security Boundaries

### 8.1 Structured Error Logging
All route handlers wrap execution in standardized `try/catch` blocks emitting structured JSON logs:
```json
{
  "timestamp": "2026-10-13T07:42:00Z",
  "level": "ERROR",
  "route": "/api/campaigns/generate",
  "userId": "usr_9b1deb4d",
  "error": "LLMInferenceTimeout",
  "platform": "youtube"
}
```

### 8.2 Security Boundaries & Input Sanitization
- **Strict Payload Limits:** Zod enforces max 2,000 characters on `topic` and max 250 characters on `targetAudience` to prevent prompt injection buffer overflows.
- **Prompt Isolation:** In Python, user inputs are strictly injected into structured Pydantic model slots within prompt templates, eliminating raw string injection risks.
- **Session Protection:** Session tokens are signed, encrypted, and stored in `HttpOnly`, `SameSite=Lax`, `Secure` cookies.
