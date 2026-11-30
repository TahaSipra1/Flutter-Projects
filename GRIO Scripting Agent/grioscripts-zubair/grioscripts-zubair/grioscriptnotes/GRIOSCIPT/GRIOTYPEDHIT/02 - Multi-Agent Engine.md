# 🤖 Multi-Agent Engine (ADK)

## 1. Dynamic File-Based Persona Architecture
GRIO does not hardcode system prompts in Python code. Instead, prompts are dynamically loaded from Markdown files in gentsGRIO/ and SKILLS grio/ at runtime:
- **Hot-Reload:** Any edit to a .md blueprint takes effect immediately on the next generation without service restart.
- **Loader:** gents/core/loader.py parses YAML frontmatter and Markdown body.
- **Pydantic Contracts:** gents/schemas.py validates inputs and outputs.

## 2. Directory Layout & Core Modules
- gents/config.py: Environment configuration and AsyncOpenAI client (get_client()).
- gents/schemas.py: Pydantic v2 schemas (CampaignInput, CardResult, CardError, RefineInput, RefineOutput).
- gents/core/loader.py: Dynamic persona and skill loader parsing 19 personas & 11 skills.
- gents/core/base_agent.py: BasePlatformAgent class with format archetype mapping and 3-stage safety filter execution.
- gents/core/deslop.py: Stage 1 lexical anti-slop scrubber (25+ corporate buzzwords, em-dash ban, quote normalizer).
- gents/core/policy.py: Stage 2 platform policy auditor (URL stripper, X 280-char threads, FB paragraphs).
- gents/core/critic.py: Stage 3 cynical evaluator (45-point eval.md rubric + auto-redraft loop).
- gents/platforms/__init__.py: Factory get_platform_agent(platform_name) with alias normalization.
- gents/orchestrator.py: Multi-platform async concurrency runner (syncio.Semaphore(6)), streaming single-line NDJSON to stdout.
- gents/refine.py: Single-card in-place refinement CLI (punchier_hook, shorter, casual, egenerate).

## 3. Communication Contract
- **Node Bridge:** src/lib/bridge.ts spawns python agents/orchestrator.py via child_process.spawn.
- **Stream Format:** Line-delimited NDJSON over stdout.
  - Success: {"type": "card", "platform": "...", "formatType": "...", "content": "...", "auditStatus": "PASSED"|"WARN"|"REMEDIATED", "charCount": ...}
  - Error: {"type": "card_error", "platform": "...", "error": "...", "retryable": true}
- **Diagnostics:** Emitted to stderr with prefix [Loader Diagnostic] or [Python Agent Trace].
