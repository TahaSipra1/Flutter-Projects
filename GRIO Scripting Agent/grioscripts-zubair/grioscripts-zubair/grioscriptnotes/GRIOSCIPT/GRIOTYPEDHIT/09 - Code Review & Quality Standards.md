# 🔍 09 - Code Review & Quality Standards

## Overview
Step 28 establishes the static analysis and code review quality gate, enforcing strict invariants across TypeScript compilation, multitenancy, error propagation, and Apple Dark design tokens.

---

## The 5 Mandatory Quality Gates

### 1. Gate 1 — Multitenant Scoping
- **Invariant**: Every database interaction in `src/app/api/` must explicitly verify tenant ownership.
- **Enforcement**:
  - `where: { userId: user.id }` on all `Campaign` queries.
  - Compound or nested verification on `CampaignCard` (`where: { id, campaign: { userId: user.id } }`).
  - Zero BOLA/IDOR leakage: requesting resources owned by other tenants returns HTTP 404 rather than revealing resource existence.

### 2. Gate 2 — Error Handling & Silent Failure Prevention
- **Invariant**: Zero unhandled promise rejections, zero empty `catch {}` blocks, and explicit HTTP error envelopes.
- **Enforcement**:
  - Valid status codes: `200` (OK), `400` (Bad Request), `401` (Unauthorized), `404` (Not Found), `500` (Internal Server Error), `504` (Gateway Timeout).
  - All background subprocesses bounded by strict timeout hard caps (60s for multi-platform orchestrator, 15s for single-card refine).

### 3. Gate 3 — TypeScript Rigor
- **Invariant**: Zero type errors (`npx tsc --noEmit` must pass with 0 errors).
- **Enforcement**:
  - Elimination of sloppy `any` casts in production paths.
  - Strict Pydantic-to-TypeScript contract mapping.
  - Proper React Suspense boundaries around dynamic search params.

### 4. Gate 4 — De-Slop & Design Token Compliance
- **Invariant**: Strict Apple Dark theme tokens and **zero third-party toast packages**.
- **Enforcement**:
  - Palette: `#121212` (canvas), `#1C1C1C` (surface), `#242424` (elevated), `#1D8CD8` (accent blue).
  - Border radius: `14px` (cards), `10px` (buttons), `6px` (chips).
  - Permanent ban on `sonner`, `react-hot-toast`, and floating alert popups.
  - All feedback uses native inline transitions (e.g. `#30D158` green checkmark with 2,000ms reset).

### 5. Gate 5 — Master Document Spec Alignment
- **Invariant**: Direct fidelity to PRD, TRD, and ADK Agent Specifications.
- **Enforcement**:
  - Complete 14-platform matrix implemented and registered in `PLATFORM_REGISTRY`.
  - 3-stage anti-slop engine (`deslop.py`, `policy.py`, `critic.py`) enforced on all generative pipelines.
  - 2-panel split-screen Studio canvas and 480px slide-over inspection drawer in `/history`.
