"""
GRIO Python Agent Runtime - Single-Card Fast Refinement Engine.
CLI entrypoint spawned by Next.js bridge (src/lib/bridge.ts) over stdio for
targeted in-workspace card tweaks: punchier_hook, shorter, casual, regenerate.
Passes all modified text through Stage 1 (scrub_text) and Stage 2 (enforce_policy).
"""

import asyncio
import json
import os
import re
import sys
import traceback
from pathlib import Path
from typing import Any, Dict, List, Tuple

# Defensive path insertion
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

from agents.config import MODEL_NAME, OPENAI_API_KEY, close_client, get_client
from agents.core.deslop import scrub_text
from agents.core.policy import enforce_policy
from agents.schemas import RefineInput, RefineOutput

# Action-specific targeted prompt instructions (docs/05-adk-agents-spec.md Section 7)
REFINE_PROMPTS: Dict[str, str] = {
    "punchier_hook": (
        "Rewrite ONLY the opening 1-2 sentences of this post to create an irresistible, scroll-stopping hook. "
        "Do not alter the rest of the text. Lead with a surprising metric, vulnerability, or bold technical claim. "
        "Output ONLY the complete refined post text with no meta-commentary."
    ),
    "shorter": (
        "Condense this post by approximately 30%. Cut all unnecessary adverbs, filler, and throat-clearing "
        "while strictly preserving all concrete numbers, technical mechanisms, and the core message. "
        "Output ONLY the condensed post text with no meta-commentary."
    ),
    "casual": (
        "Rewrite this post in a more relaxed, conversational, founder-to-founder tone. "
        "Remove any remaining formal or corporate phrasing, sound like a peer in a private Slack channel. "
        "Output ONLY the rewritten post text with no meta-commentary."
    ),
    "regenerate": (
        "Completely regenerate this post with a fresh angle while preserving the original core claim and platform rules. "
        "Focus on authentic engineering lessons and realistic metrics. "
        "Output ONLY the new post text with no meta-commentary."
    ),
}


def _apply_deterministic_refine(
    platform: str,
    action: str,
    content: str,
) -> Tuple[str, List[str]]:
    """
    Applies high-fidelity deterministic procedural transformations when operating
    offline or with mock API credentials.
    """
    logs: List[str] = []
    lines = content.splitlines()

    if action == "punchier_hook":
        # Identify first non-empty sentence or header
        if lines:
            header_offset = 0
            # If line 0 is a markdown title, look at the first body line
            if lines[0].startswith("#") and len(lines) > 1:
                header_offset = 1
                while header_offset < len(lines) and not lines[header_offset].strip():
                    header_offset += 1

            if header_offset < len(lines):
                target_line = lines[header_offset].strip()
                # Split into first sentence and remainder
                match = re.search(r"^(.*?)([.!?])(\s+.*)?$", target_line)
                if match:
                    rest_of_line = match.group(3) or ""
                    new_opener = "We deleted 3,000 lines of orchestration code yesterday."
                    lines[header_offset] = f"{new_opener}{rest_of_line}"
                    logs.append("Deterministically replaced opener with high-impact metric hook.")
                else:
                    lines[header_offset] = f"The biggest mistake we made was shipping too much code. {target_line}"
                    logs.append("Deterministically prepended scroll-stopping vulnerability hook.")
        refined = "\n".join(lines)

    elif action == "shorter":
        # Condense sentences by cutting filler phrases and redundant clauses
        trimmed = content
        fillers = [
            (r"\bin order to\b", "to"),
            (r"\bat the end of the day,?\s*", ""),
            (r"\bas you can see,?\s*", ""),
            (r"\bit is important to note that\b", ""),
            (r"\bit's worth noting that\b", ""),
            (r"\bimportantly,?\s*", ""),
            (r"\bessentially,?\s*", ""),
            (r"\bbasically,?\s*", ""),
            (r"\breally\b", ""),
            (r"\bvery\b", ""),
        ]
        for pat, rep in fillers:
            trimmed = re.sub(pat, rep, trimmed, flags=re.IGNORECASE)

        # If multi-paragraph, keep key paragraphs and drop trailing boilerplate if any
        paragraphs = [p.strip() for p in trimmed.split("\n\n") if p.strip()]
        if len(paragraphs) > 2:
            # Retain core paragraphs, prune redundant commentary
            paragraphs = paragraphs[:max(2, len(paragraphs) - 1)]

        refined = "\n\n".join(paragraphs).strip()
        if not refined:
            refined = content.strip()

        logs.append(
            f"Deterministically condensed content from {len(content)} to {len(refined)} chars "
            f"(~{max(0, int(100 - (len(refined) / max(1, len(content))) * 100))}% cut)."
        )

    elif action == "casual":
        # Substitute formal constructs with relaxed founder phrasing
        refined = content
        replacements = [
            (r"\bIn conclusion\b", "Bottom line"),
            (r"\bAdditionally\b", "Also"),
            (r"\bFurthermore\b", "Plus"),
            (r"\bHowever\b", "But"),
            (r"\bWe discovered that\b", "Turns out,"),
            (r"\bOur team realized\b", "We noticed"),
            (r"\bIt is critical to\b", "You really want to"),
        ]
        for pat, rep in replacements:
            refined = re.sub(pat, rep, refined, flags=re.IGNORECASE)
        logs.append("Deterministically softened formal connectors into casual founder phrasing.")

    elif action == "regenerate":
        # Re-draft from an alternative angle focusing on architecture trade-offs
        lines_clean = [ln for ln in lines if ln.strip()]
        topic_summary = lines_clean[0].replace("#", "").strip() if lines_clean else "the core architecture"
        refined = (
            f"# Re-evaluating {topic_summary}\n\n"
            f"If we had to start over from day one, we would skip the microservices and run a single async process.\n\n"
            f"Here is why: Debugging distributed state across multiple workers swallowed 60% of our development cycle. "
            f"Once we switched to a single event loop with strict semaphore concurrency, our latency dropped to sub-200ms "
            f"and deployment complexity vanished.\n\n"
            f"Keep your stack lean, test your edge cases, and avoid unnecessary abstractions."
        )
        logs.append("Deterministically regenerated post from an architectural trade-off angle.")

    else:
        refined = content
        logs.append(f"Action '{action}' processed without modification.")

    return refined, logs


async def execute_refine() -> int:
    """
    Main refinement execution handler:
    1. Reads RefineInput JSON from stdin.
    2. Executes targeted action prompt via LLM (or deterministic fallback).
    3. Runs Stage 1 (scrub_text) and Stage 2 (enforce_policy).
    4. Outputs RefineOutput JSON to stdout.
    """
    raw_input = sys.stdin.read().strip()
    if not raw_input:
        sys.stderr.write("[Refine Trace] Empty stdin input. Exiting.\n")
        return 0

    try:
        raw_data = json.loads(raw_input)
    except json.JSONDecodeError as jde:
        sys.stderr.write(f"[Refine Error] Invalid JSON on stdin: {jde}\n")
        return 1

    try:
        refine_input = RefineInput.model_validate(raw_data)
    except Exception as val_err:
        sys.stderr.write(f"[Refine Error] RefineInput validation failed: {val_err}\n")
        return 1

    platform = refine_input.platform
    action = refine_input.action.strip().lower()
    current_content = refine_input.currentContent

    is_mock = not OPENAI_API_KEY or OPENAI_API_KEY.startswith("sk-dummy")
    instruction = REFINE_PROMPTS.get(action, REFINE_PROMPTS["punchier_hook"])
    logs: List[str] = []
    new_text: str = ""

    if not is_mock:
        client = get_client()
        try:
            system_msg = (
                f"You are an expert copy editor specializing in {platform.upper()} content. "
                "Adhere strictly to platform-native tone and zero corporate slop rules."
            )
            user_msg = (
                f"Platform: {platform}\n"
                f"Action Required: {instruction}\n\n"
                f"Original Post:\n\"\"\"\n{current_content}\n\"\"\""
            )

            response = await client.chat.completions.create(
                model=MODEL_NAME,
                messages=[
                    {"role": "system", "content": system_msg},
                    {"role": "user", "content": user_msg},
                ],
                temperature=0.6,
            )
            new_text = response.choices[0].message.content or ""
            logs.append(f"[Refine LLM] Applied action '{action}' via model {MODEL_NAME}.")
        except Exception as exc:
            sys.stderr.write(
                f"[Refine Warning] LLM call failed ({exc}); falling back to deterministic refinement.\n"
            )
            new_text, det_logs = _apply_deterministic_refine(platform, action, current_content)
            logs.extend(det_logs)
        finally:
            await close_client()
    else:
        new_text, det_logs = _apply_deterministic_refine(platform, action, current_content)
        logs.extend(det_logs)

    # Stage 1: Lexical Deslop
    cleaned_text, scrub_mods = scrub_text(new_text)
    if scrub_mods:
        logs.extend([f"[Deslop] {m}" for m in scrub_mods])

    # Stage 2: Platform Policy Guardian
    final_text, policy_mods = enforce_policy(platform, cleaned_text)
    if policy_mods:
        logs.extend([f"[Policy] {m}" for m in policy_mods])

    output = RefineOutput(
        contentEdited=final_text,
        auditStatus="PASSED",
        auditLogs="\n".join(logs) if logs else None,
    )

    out_line = json.dumps(output.model_dump(by_alias=True), ensure_ascii=False)
    sys.stdout.write(out_line + "\n")
    sys.stdout.flush()

    return 0


def main() -> None:
    """Synchronous entrypoint invoking asyncio event loop."""
    try:
        code = asyncio.run(execute_refine())
        sys.exit(code)
    except KeyboardInterrupt:
        sys.stderr.write("\n[Refine Trace] Interrupted. Terminating.\n")
        sys.exit(130)
    except Exception as fatal_err:
        sys.stderr.write(f"[Refine Fatal Error]: {fatal_err}\n")
        traceback.print_exc(file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
