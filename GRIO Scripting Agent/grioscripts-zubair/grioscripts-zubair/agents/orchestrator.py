"""
GRIO Python Agent Runtime - Master Concurrency Orchestrator.
CLI entrypoint spawned by Next.js bridge (src/lib/bridge.ts) over stdio.
Reads CampaignInput JSON from stdin, coordinates concurrent multi-platform generation
throttled by asyncio.Semaphore(6), streams single-line NDJSON records to stdout,
and directs diagnostic trace logs to stderr.
"""

import asyncio
import json
import os
import sys
import traceback
from pathlib import Path

# Defensive path insertion for relative & absolute invocations
_PROJECT_ROOT = Path(__file__).resolve().parent.parent
_AGENTS_DIR = Path(__file__).resolve().parent
if str(_PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(_PROJECT_ROOT))
if str(_AGENTS_DIR) not in sys.path:
    sys.path.insert(0, str(_AGENTS_DIR))

# Ensure UTF-8 standard streams on Windows
if hasattr(sys.stdin, "reconfigure"):
    sys.stdin.reconfigure(encoding="utf-8")
if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")
if hasattr(sys.stderr, "reconfigure"):
    sys.stderr.reconfigure(encoding="utf-8")

from agents.config import close_client, get_client
from agents.platforms import get_platform_agent
from agents.schemas import CampaignInput, CardError, CardResult

# Maximum concurrent LLM generation tasks (docs/03-backend-architecture.md Section 5.2)
CONCURRENCY_LIMIT = 6


async def process_platform(
    semaphore: asyncio.Semaphore,
    client,
    campaign_input: CampaignInput,
    platform_req,
) -> None:
    """
    Worker task for a single platform generation:
    1. Acquires concurrency semaphore.
    2. Invokes platform agent generate() with 3-stage anti-slop pipeline.
    3. Serializes CardResult to single-line NDJSON and flushes immediately to stdout.
    4. On failure: logs traceback to stderr, emits CardError NDJSON line to stdout.
    """
    platform_name = platform_req.platform
    sub_options = platform_req.subOptions or {}

    async with semaphore:
        try:
            agent = get_platform_agent(platform_name)
            result: CardResult = await agent.generate(
                client=client,
                input_data=campaign_input,
                sub_options=sub_options,
            )

            # BridgeCardPayload contract matching src/lib/bridge.ts
            output_payload = {
                "type": "card",
                "platform": platform_name,
                "formatType": result.formatType,
                "content": result.content,
                "auditStatus": result.auditStatus,
                "charCount": result.charCount,
                "auditLogs": result.auditLogs,
            }

            line = json.dumps(output_payload, ensure_ascii=False)
            sys.stdout.write(line + "\n")
            sys.stdout.flush()

        except Exception as exc:
            # Silent Failure Hunter: Diagnostic trace to stderr, structured error line to stdout
            sys.stderr.write(
                f"[Orchestrator Platform Error] Generation failed for '{platform_name}': {exc}\n"
            )
            traceback.print_exc(file=sys.stderr)
            sys.stderr.flush()

            error_payload = {
                "type": "card_error",
                "platform": platform_name,
                "error": str(exc),
                "retryable": True,
            }

            err_line = json.dumps(error_payload, ensure_ascii=False)
            sys.stdout.write(err_line + "\n")
            sys.stdout.flush()


async def run_orchestrator() -> int:
    """
    Main orchestrator execution loop:
    1. Reads full JSON payload from stdin.
    2. Validates against CampaignInput schema.
    3. Dispatches platform tasks with Semaphore(6).
    4. Cleans up client pool.
    """
    raw_input = sys.stdin.read().strip()
    if not raw_input:
        sys.stderr.write("[Orchestrator Trace] Received empty stdin. Exiting cleanly.\n")
        return 0

    try:
        raw_data = json.loads(raw_input)
    except json.JSONDecodeError as jde:
        sys.stderr.write(f"[Orchestrator Error] Invalid JSON received on stdin: {jde}\n")
        err_payload = {
            "type": "card_error",
            "platform": "orchestrator",
            "error": f"Invalid JSON payload: {jde}",
            "retryable": False,
        }
        sys.stdout.write(json.dumps(err_payload) + "\n")
        sys.stdout.flush()
        return 1

    try:
        campaign_input = CampaignInput.model_validate(raw_data)
    except Exception as val_err:
        sys.stderr.write(f"[Orchestrator Error] CampaignInput validation failed: {val_err}\n")
        err_payload = {
            "type": "card_error",
            "platform": "orchestrator",
            "error": f"Schema validation error: {val_err}",
            "retryable": False,
        }
        sys.stdout.write(json.dumps(err_payload) + "\n")
        sys.stdout.flush()
        return 1

    client = get_client()
    semaphore = asyncio.Semaphore(CONCURRENCY_LIMIT)

    tasks = [
        process_platform(semaphore, client, campaign_input, p)
        for p in campaign_input.platforms
    ]

    try:
        await asyncio.gather(*tasks, return_exceptions=True)
    finally:
        await close_client()

    return 0


def main() -> None:
    """Synchronous entrypoint invoking asyncio event loop."""
    try:
        exit_code = asyncio.run(run_orchestrator())
        sys.exit(exit_code)
    except KeyboardInterrupt:
        sys.stderr.write("\n[Orchestrator Trace] Received interrupt signal. Terminating.\n")
        sys.exit(130)
    except Exception as fatal_err:
        sys.stderr.write(f"[Orchestrator Fatal Error]: {fatal_err}\n")
        traceback.print_exc(file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
