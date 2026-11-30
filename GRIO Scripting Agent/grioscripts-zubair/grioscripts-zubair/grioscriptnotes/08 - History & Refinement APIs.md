# ⚡ 08 - History & Refinement APIs

## Overview
Phase 5 implements single-card fast AI refinement and historical campaign inspection, completing the full lifecycle loop of GRIO content production.

---

## 1. Fast Single-Card Refinement (`POST /api/cards/[id]/refine`)
- **CLI Subprocess**: Spawns `python agents/refine.py` over stdio with an execution timeout cap of 15 seconds.
- **Actions Supported**:
  - `punchier_hook`: Sharpens opening sentences to optimize retention according to platform mechanics.
  - `shorter`: Condenses body text by ~30% while retaining structural hooks and calls-to-action.
  - `casual`: Softens voice into relatable founder storytelling.
  - `regenerate`: Full redraft utilizing the platform generator.
  - `deslop`: Deterministic lexical buzzword stripping and channel policy enforcement without triggering unnecessary LLM rewrites.
- **Relational Sync**: Recalculates `charCount` and updates `contentEdited`, `auditStatus`, and `auditLogs` on `CampaignCard` in PostgreSQL via Prisma.

---

## 2. In-Line Text Auto-Saving (`PUT /api/cards/[id]`)
- **Endpoint**: `PUT /api/cards/[id]`
- **Payload**: `{ "contentEdited": string }`
- **Security**: Verifies multitenant scoping (`campaign.userId === user.id`).
- **Response**: Updated `CampaignCard` with refreshed `charCount`.

---

## 3. Campaign History Archive (`/api/campaigns`)
- **List Endpoint (`GET /api/campaigns`)**:
  - Scoped strictly to authenticated `userId`.
  - Ordered by `createdAt: 'desc'` with included platform cards.
  - Paginated (`page`, `limit`, default 20 per page).
- **Single Lookup (`GET /api/campaigns/[id]`)**:
  - Retrieves campaign details and all generated platform cards.
- **Cascade Deletion (`DELETE /api/campaigns/[id]`)**:
  - Verifies ownership and cascades deletion to child `CampaignCard` records via PostgreSQL foreign key constraints.
