# 🏗️ Architecture Overview

## 1. High-Level Architecture
GRIO runs as a hybrid Next.js 14 App Router (Node.js) + Python 3.14 AI Runtime operating over local stdio IPC.

`
[ Next.js 14 App Router ]
       │
       ▼ (child_process.spawn)
[ src/lib/bridge.ts ] ───(stdin JSON)───▶ [ agents/orchestrator.py ]
       ▲                                            │
       │ (stdout NDJSON Stream)                     ▼
       └─────────────────────────────────── [ asyncio.Semaphore(6) ]
                                                    │
                                           [ 14 Platform Pipelines ]
                                                    │
                                           [ 3-Stage Anti-Slop ]
`

## 2. Invariants
- 100% Standalone in E:\GRIOSCRIPT (zero RIO runtime dependencies).
- Apple Dark Mode tokens (#121212 canvas, #1C1C1C card, #1D8CD8 accent).
- Zero third-party toast libraries (inline transitions only).
- Zero AI slop (lexical scrubber, policy compliance, adversarial critic).

---

## 🗺️ Interactive Archify Visual Diagrams
Two self-contained interactive HTML diagrams are available to visually inspect and trace the system:
1. **[Master System Architecture Map](../docs/grio-architecture.html)**:
   - Explores all 6 tiers (Studio UI, API routes, stdio Bridge, Python runtime, 3-stage Anti-Slop, 14 platform pipelines, PostgreSQL).
   - Features node inspection cards, file links, and animated flow path tracers (`Trace Generation Flow`, `Trace De-Slop Flow`).
2. **[Request Lifecycle Sequence Diagram](../docs/grio-request-lifecycle.html)**:
   - Interactive sequence trace across all system lifelines (User, UI, API, Bridge, Python, Safety, DB).
   - Features step-by-step playback slider, live payload inspectors, and scenario filters (14-Channel Generation, Single-Card Refine, History Re-hydration).
