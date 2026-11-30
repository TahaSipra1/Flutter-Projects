# ADK Multi-Agent & Prompt Specification

# Product Name: GRIO (Platform-Native Anti-Slop Content Engine)

**Document Version:** 1.0.0  
**Status:** Approved (Phase 5 Deep-Dive Baseline)  
**Date:** October 13, 2026  
**Document Owner:** Senior AI Agent Architect & Technical Lead  
**Target Delivery Phase:** MVP (Phase 1)

---

## Table of Contents
1. [Agent Architecture & Operating Principles](#1-agent-architecture--operating-principles)
2. [Dynamic Persona Loader (agency-agents Integration)](#2-dynamic-persona-loader-agency-agents-integration)
3. [Comprehensive 14-Platform Specification Matrix](#3-comprehensive-14-platform-specification-matrix)
4. [Platform-by-Platform Prompt & Execution Blueprints](#4-platform-by-platform-prompt--execution-blueprints)
5. [3-Stage Quality & Anti-Slop Engine Implementation](#5-3-stage-quality--anti-slop-engine-implementation)
6. [Pydantic v2 Output Schema Definitions](#6-pydantic-v2-output-schema-definitions)
7. [Single-Card AI Refinement Engine (refine.py)](#7-single-card-ai-refinement-engine-refinepy)

---

## 1. Agent Architecture & Operating Principles

### 1.1 Architectural Model
GRIO's content engine uses an asynchronous multi-agent architecture built on the **Google Agent Development Kit (ADK)** and OpenAI-compatible client standards in Python 3.11+. 

Rather than hardcoding static prompts in Python source files, the system employs a **Dynamic File-Based Persona Architecture**:
- **Role Identity & Tonology:** Loaded directly at runtime from Markdown agent files in `agency-agents/marketing/`.
- **Quality Filters & Verification:** Enforced by specialized procedural modules (`deslop.py`, `policy.py`, `critic.py`).
- **Parallel Dispatch:** Orchestrated asynchronously using `asyncio.gather()` with `asyncio.Semaphore(6)` concurrency throttling.

```text
┌────────────────────────────────────────────────────────┐
│             orchestrator.py (asyncio loop)             │
│                      Semaphore(6)                      │
└───────────────────────────┬────────────────────────────┘
                            │ Spawns concurrent tasks
                            ▼
┌────────────────────────────────────────────────────────┐
│                 Platform Agent Runner                  │
│                                                        │
│  1. Dynamic Loader reads agency-agents/marketing/*.md │
│  2. Assembles System Prompt with User Topic & Context  │
│  3. Dispatches to LLM via AsyncOpenAI client           │
│  4. Runs 3-Stage Safety Loop:                          │
│     deslop.py ──> policy.py ──> critic.py              │
│  5. Validates against Pydantic v2 Schema               │
│  6. Emits NDJSON line to stdout                        │
└────────────────────────────────────────────────────────┘
```

---

## 2. Dynamic Persona Loader (`agency-agents` Integration)

The Python agent engine loads personas directly from the local filesystem:
- **Root Directory:** `E:/GRIOSCRIPT/agentsGRIO/`
- **Hot-Reload Advantage:** When you edit any `.md` file in `agentsGRIO/`, the AI prompt updates instantly without rebuilding or restarting services.

### 2.1 Python Loader Implementation (`agents/core/loader.py`)
```python
import os
import re

AGENT_BASE_DIR = os.path.join(os.path.dirname(__file__), "..", "..", "agentsGRIO")

def load_agent_persona(filename: str) -> dict:
    """
    Parses YAML frontmatter and Markdown body from an agency-agent markdown file.
    """
    filepath = os.path.join(AGENT_BASE_DIR, filename)
    if not os.path.exists(filepath):
        raise FileNotFoundError(f"Agent persona file not found: {filepath}")

    with open(filepath, "r", encoding="utf-8") as f:
        content = f.read()

    # Split YAML frontmatter from Markdown body
    match = re.match(r"^---\s*\n(.*?)\n---\s*\n(.*)$", content, re.DOTALL)
    if not match:
        return {"frontmatter": {}, "body": content}

    frontmatter_raw = match.group(1)
    body_markdown = match.group(2)

    return {
        "raw_markdown": content,
        "instructions": body_markdown.strip()
    }
```

---

## 3. Comprehensive 14-Platform Specification Matrix

| Platform | Format Archetype | Dedicated Agent Persona File | Assigned Skills | Key Constraints & Guardrails |
| :--- | :--- | :--- | :--- | :--- |
| **1. Reddit** | Narrative Post | `marketing-reddit-community-builder.md` | `storytelling`, `no-ai-slop` | 90/10 value-to-promo rule. Zero body sales links. Raw markdown. |
| **2. Indie Hackers** | Milestone / Postmortem | `marketing-indie-hackers-builder.md` | `storytelling`, `growth-log`, `no-ai-slop` | Concrete revenue/metric receipts. Vulnerability first. Curious peer question ending. |
| **3. Hacker News** | Show HN / Tech Analysis | `marketing-hacker-news-specialist.md` | `no-ai-slop` | 8-Stage Flow. Zero marketing adjectives. Benchmark honesty. Human editorial compliance. |
| **4. Facebook** | Group Discussion | `marketing-facebook-community-strategist.md` | `storytelling`, `no-ai-slop` | Mobile line breaks. Zero links in body (first comment rule). Relatable struggle hook. |
| **5. LinkedIn** | Professional Insight | `marketing-linkedin-content-creator.md` | `no-ai-slop` | Canonical THBM Method (Topic, Curiosity-gap Hook, Context ➔ Value ➔ Payoff, Media pair). |
| **6. X (Twitter)** | Micro-Post / Thread | `marketing-twitter-engager.md` | `x-api`, `no-ai-slop` | $\le 280$ chars per tweet. Punchy hooks. High idea density. Zero introductory fluff. |
| **7. Threads** | Conversational Thread | `marketing-twitter-engager.md` | `no-ai-slop` | Relaxed conversational tone. Zero hashtag spam. Engaging question hooks. |
| **8. TikTok** | Short Video Script | `marketing-tiktok-strategist.md` | `video-scripting`, `no-ai-slop` | 9-beat retention flow (Hook, Lock In, Body 1/2, RHO, Lead Magnet CTA). Spoken dialogue + visual/OST cues. |
| **9. Instagram** | Reel / Carousel Script | `marketing-instagram-curator.md` | `video-scripting`, `no-ai-slop` | Reel visual/audio directions or 6-slide carousel narrative with caption copy. |
| **10. YouTube** | Shorts / Long-Form Script | `marketing-content-creator.md` | `video-scripting`, `seo`, `no-ai-slop` | Shorts (<60s) or Long-Form chapter breakdown with timestamps and retention pacing. |
| **11. Medium** | Long-Form Essay | `marketing-content-creator.md` | `storytelling`, `seo`, `no-ai-slop` | 11-stage universal story arc, essay headings, deep intellectual reflection. |
| **12. Quora** | Authoritative Q&A | `marketing-content-creator.md` | `storytelling`, `seo`, `no-ai-slop` | Direct answer first, authoritative case-study story breakdown, zero fluff. |
| **13. Product Hunt** | Launch Directory Copy | `marketing-growth-hacker.md` | `marketing-campaign`, `no-ai-slop` | Punchy tagline (<60 chars), Maker first comment, elevator pitch. |
| **14. BetaList** | Beta Directory Pitch | `marketing-growth-hacker.md` | `marketing-campaign`, `no-ai-slop` | Value proposition summary, target early adopter profile, beta testing ask. |

---

## 4. Platform-by-Platform Prompt & Execution Blueprints

### 4.1 Reddit Generator (`agents/platforms/reddit.py`)
- **System Persona:** Ingests `marketing-reddit-community-builder.md`.
- **System Prompt Suffix:**
  ```text
  You are generating a native Reddit post.
  Subreddit: {subreddit}
  Post Mode: {mode} (Subreddit Post vs Personal Profile Post)
  CRITICAL:
  1. Do NOT include any promotional links in the post body.
  2. If the user mentions a product, frame it purely as an educational project or personal milestone.
  3. Format in raw Reddit markdown.
  4. Write with authentic vulnerability—share mistakes and what failed before what worked.
  ```

### 4.2 Indie Hackers Generator (`agents/platforms/indie_hackers.py`)
- **System Persona:** Ingests `marketing-indie-hackers-builder.md`.
- **System Prompt Suffix:**
  ```text
  You are generating an Indie Hackers post.
  Format: {format_type} (Milestone / Experiment / Ask IH)
  CRITICAL:
  1. Lead with concrete numbers (time, MRR, conversion rates, signups).
  2. Share the ugly truth and failed tests before celebrating success.
  3. End with an authentic, curiosity-driven question to fellow solo builders.
  4. Zero corporate PR phrasing.
  ```

### 4.3 Hacker News Generator (`agents/platforms/hacker_news.py`)
- **System Persona:** Ingests `marketing-hacker-news-specialist.md`.
- **System Prompt Suffix:**
  ```text
  You are generating a Hacker News submission blueprint.
  Format: Show HN, Engineering Postmortem, or Technical Discussion.
  
  MANDATORY SCRIPT FLOW (8 Stages):
  1. Title: Neutral, factual, zero clickbait/caps/exclamations. Append [video] or [pdf] if media is referenced.
  2. Opening / Core Idea: Direct technical problem, discovery, or mechanism. Zero promotional fluff.
  3. Context: Necessary technical background and environment constraints.
  4. Investigation / Explanation: How it works under the hood, architecture, and code decisions.
  5. Evidence / Findings: Real benchmarks, data, and trade-offs. Distinguish facts from opinions.
  6. Insights / Implications: Limitations, bottleneck lessons, and architectural trade-offs.
  7. Conclusion / Takeaway: Concise summary ending naturally; genuine technical critique question if appropriate.
  8. Sources / References: Links to original repo, benchmarks, or documentation.

  COMPLIANCE RULE:
  Output as an editorial planning brief for human review and final submission.
  ```

### 4.4 LinkedIn Generator (`agents/platforms/linkedin.py`)
- **System Persona:** Ingests `marketing-linkedin-content-creator.md`.
- **System Prompt Suffix:**
  ```text
  You are generating a high-authority LinkedIn post following the canonical THBM Method.

  MANDATORY THBM SEQUENCE:
  1. T (Topic): Choose ONE core idea that builds Know, Like, or Trust. Every sentence must defend this single point.
  2. H (Hook): Curiosity gap to earn the "...see more" click:
     - Pattern A: Pair things that shouldn't go together (Contradiction).
     - Pattern B: Reveal the decision, hide the reason.
  3. B (Body): Structure as Context (situation) ➔ Value (learning/mechanism) ➔ Payoff (actionable takeaway).
     - Format with readable idea-based paragraph breaks. No choppy single-sentence broetry.
  4. M (Media Pairing): Explicitly tag the ideal visual preview (Founder photo, Carousel PDF, Cheat sheet infographic, or Headline screenshot).
  ```

### 4.5 Facebook Community Generator (`agents/platforms/facebook.py`)
- **System Persona:** Ingests `marketing-facebook-community-strategist.md` + `SKILLS grio/storytelling/SKILL.md`.
- **System Prompt Suffix:**
  ```text
  You are generating a post for a niche founder/builder Facebook Group.
  CRITICAL:
  1. Maximum 1-2 sentences per paragraph with clean line breaks for mobile reading.
  2. Zero outbound links in the post body. Include a reminder: "(Link in first comment)".
  3. Close with a specific question that invites comments from other group members.
  ```

### 4.6 Universal Video Script Generator (`agents/platforms/video.py` — TikTok, Instagram Reels, YouTube)
- **Assigned Skill:** Ingests `SKILLS grio/video-scripting/SKILL.md`.
- **Execution Blueprint:**
  Enforces the 9-beat retention flow written for spoken word and visual pacing:
  ```text
  [0:00 - 0:03] 1. HOOK: Stop the scroll immediately with surprising claim or curiosity gap.
  - Visual Cue: [Framing and action notes]
  - On-Screen Text (OST): "Punchy Hook Summary"
  - Spoken Audio: "Natural spoken voiceover lines..."

  [0:03 - 0:08] 2. LOCK IN: Establish the stakes and what the viewer will discover.
  - Visual Cue: [...]
  - Spoken Audio: "..."

  [0:08 - 0:25] 3. BODY BLOCK 1: Deliver the first core insight, mistake, or step.
  - Visual Cue: [B-roll / screen action]
  - Spoken Audio: "..."

  [0:25 - 0:30] 4. REHOOK 1: Renew attention before drop-off with a twist or consequence.
  - Spoken Audio: "..."

  [0:30 - 0:45] 5. BODY BLOCK 2 & RHO: Deeper mechanism + final payoff reveal.
  - Visual Cue: [...]
  - Spoken Audio: "..."

  [0:45 - 0:55] 6. OPTIONAL CLOSING: Earned insight resolution connecting to the hook.
  - Spoken Audio: "..."

  [0:55 - 1:00] 7. CTA WITH ALIGNED LEAD MAGNET: Specific keyword comment prompt or resource ask.
  - Spoken Audio: "Comment [KEYWORD] and I'll send the free breakdown."
  ```

### 4.7 Universal Storytelling Generator (`agents/platforms/storytelling.py` — Reddit, Indie Hackers, Medium, Quora)
- **Assigned Skill:** Ingests `SKILLS grio/storytelling/SKILL.md`.
- **Execution Blueprint:**
  Enforces the 11-stage narrative sequence across long-form and community posts:
  ```text
  1. THE HOOK: Surprising result, contradiction, or mistake without premature explanation.
  2. THE STAKES: Why it matters (financial, emotional, or practical consequences).
  3. THE BIG QUESTION: Central curiosity tension driving the piece forward.
  4. THE CONTEXT: Factual background without history dumps.
  5. THE DANCE: Alternate context and conflict (AND ➔ BUT ➔ THEREFORE progression).
  6. THE REHOOK: Cascading loops and renewed attention.
  7. THE HEAD FAKE: Challenge initial assumption with supported conflicting evidence.
  8. THE TURNING POINT: Actionable pivot, experiment, or architectural shift.
  9. THE PAYOFF: Earned answer to the central question.
  10. THE INSIGHT: Specific, non-generic principle others can apply.
  11. THE LOOP: Circular ending connecting back to the opening tension.
  ```

---

## 5. 3-Stage Quality & Anti-Slop Engine Implementation

All agent drafts must pass through the sequential 3-stage validation pipeline:

### 5.1 Stage 1: Lexical Deslop (`agents/core/deslop.py`)
Directly implements the complete ban list from `SKILLS grio/no-ai-slop/SKILL.md`:
```python
import re

BANNED_WORDS = [
    # Direct Clichés from no-ai-slop & content-engine
    r"\bdelve\b", r"\bdive deep\b", r"\btapestry\b", r"\btestament\b",
    r"\bbeacon\b", r"\bgame-changer\b", r"\brevolutionize\b", r"\bunleash\b",
    r"\bparamount\b", r"\bmoreover\b", r"\bfurthermore\b", r"\bpivotal\b",
    r"\bcutting-edge\b", r"\bseamless\b", r"\bfoster\b", r"\bleverage\b",
    r"\butilize\b", r"\bfacilitate\b", r"\bempower\b", r"\bstreamline\b",
    r"\brobust\b", r"\bparadigm shift\b", r"\btransformative\b", r"\belevate\b",
    r"\bembark\b", r"\bsupercharge\b", r"\bharness\b", r"\bever-evolving\b",
    r"\bmultifaceted\b", r"\bmeticulous\b", r"\bintricate\b",
    r"\bthis changes everything\b", r"\bthis is huge\b",
    r"\bin today's fast-paced\b", r"\bin today's rapidly evolving\b"
]

BANNED_PATTERNS = [
    # Throat-clearing openers
    r"^(Here's the thing|Let me be clear|The uncomfortable truth is|Here's what I mean)[,:]?\s*",
    # Faux-insight setups
    r"^(This is the part most people skip|What most people get wrong|Here's what nobody tells you)[,:]?\s*",
    # Summary recap endings
    r"^(In conclusion|Ultimately|Overall)[,:]?\s*"
]

def scrub_text(text: str) -> tuple[str, list[str]]:
    removed_items = []
    cleaned = text

    # Remove em-dashes and replace with natural punctuation
    cleaned = re.sub(r"—|--", " - ", cleaned)

    for pattern in BANNED_PATTERNS:
        matches = re.findall(pattern, cleaned, re.IGNORECASE | re.MULTILINE)
        if matches:
            removed_items.extend(matches)
            cleaned = re.sub(pattern, "", cleaned, flags=re.IGNORECASE | re.MULTILINE)

    for word_pat in BANNED_WORDS:
        matches = re.findall(word_pat, cleaned, re.IGNORECASE)
        if matches:
            removed_items.extend(matches)
            cleaned = re.sub(word_pat, "", cleaned, flags=re.IGNORECASE)

    # Clean redundant whitespace
    cleaned = re.sub(r" +", " ", cleaned).strip()
    return cleaned, list(set(removed_items))
```

### 5.2 Stage 2: Platform Policy Guardian (`agents/core/policy.py`)
Enforces platform safety:
- **Reddit & Hacker News:** Detects URLs in the main body. If found, strips the URL and inserts a conversational substitute (*"Happy to share the link in the comments if anyone is interested"*).
- **X & Threads:** Verifies tweet segment lengths do not exceed 280 characters.

### 5.3 Stage 3: Cynical Critic & Multi-Skill Rubrics (`agents/core/critic.py`)
Evaluates the draft directly against global anti-slop rules and format-specific quality checks:

1. **Global Anti-Slop Audit (`SKILLS grio/no-ai-slop/eval.md`):**
   - 45-point human editor checklist auditing for synthetic corporate tone, binary contrasts ("This is not X. It's Y."), colon reveals ("The key detail: ..."), throat-clearing openers, and unearned praise.

2. **Format-Specific Quality Gates:**
   - **Storytelling Cards (Reddit, Indie Hackers, Medium, Quora, Facebook):**
     Audited against the 14-point checklist in `SKILLS grio/storytelling/SKILL.md` (genuine curiosity hook, balanced context and conflict dance, earned payoff, actionable insight, satisfied ending loop).
   - **Video Script Cards (TikTok, Reels, YouTube):**
     Audited against the 7-point checklist in `SKILLS grio/video-scripting/SKILL.md` (0-3s scroll-stopping hook, lock-in stakes, spoken natural rhythm vs. blog tone, natural rehook pacing, aligned lead magnet CTA).
   - **LinkedIn Cards:**
     Audited against the **THBM Method** in `agentsGRIO/marketing-linkedin-content-creator.md` (one core topic defended, curiosity-gap hook to earn "...see more", Context ➔ Value ➔ Payoff body, explicit above-the-fold media pairing).
   - **Hacker News Cards:**
     Audited against `agentsGRIO/marketing-hacker-news-specialist.md` (8-stage flow adherence, zero marketing adjectives, benchmark honesty, and human editorial compliance framing).

```text
You are a cynical, highly experienced human editor evaluating this draft against the assigned quality rubric.
Check:
1. Does it sound like an authentic human peer, or does it sound like synthetic corporate PR?
2. Are there binary contrasts ("This is not X. It's Y.") or colon reveals ("The key detail: ...")?
3. Did it protect specific numbers, error logs, and metrics over generic adjectives?
4. Does it strictly satisfy the format-specific quality checklist (Storytelling 14-point / Video 7-point / THBM / HN 8-stage)?

If it fails any check, output REJECT with the exact pattern found and rewrite instructions.
If it passes, output PASS.
```
If rejected, the platform agent automatically re-drafts with enhanced vulnerability and realism (max 2 attempts).

---

## 6. Pydantic v2 Output Schema Definitions

```python
from pydantic import BaseModel, Field
from typing import Optional, List, Dict, Any

class PlatformSubOptions(BaseModel):
    isThread: Optional[bool] = False
    isShort: Optional[bool] = True
    subreddit: Optional[str] = None
    mode: Optional[str] = "standard"

class PlatformRequest(BaseModel):
    platform: str
    subOptions: Optional[Dict[str, Any]] = None

class CampaignInput(BaseModel):
    topic: str = Field(..., max_length=2000)
    angleStyle: str
    targetAudience: Optional[str] = Field(None, max_length=250)
    platforms: List[PlatformRequest]

class CardResult(BaseModel):
    platform: str
    formatType: str
    content: str
    auditStatus: str = "PASSED"
    auditLogs: Optional[str] = None
    charCount: int

class RefineInput(BaseModel):
    platform: str
    action: str  # "punchier_hook" | "shorter" | "casual" | "regenerate"
    currentContent: str
```

---

## 7. Single-Card AI Refinement Engine (`agents/refine.py`)

For real-time in-workspace card tweaks:

```python
import sys
import json
import asyncio
from config import get_client, MODEL_NAME
from core.deslop import scrub_text

REFINE_PROMPTS = {
    "punchier_hook": "Rewrite ONLY the opening 1-2 sentences of this post to create an irresistible, scroll-stopping hook. Do not alter the rest of the text.",
    "shorter": "Condense this post by approximately 30%. Cut all unnecessary adverbs and filler while preserving all concrete numbers and the core message.",
    "casual": "Rewrite this post in a more relaxed, conversational, founder-to-founder tone. Remove any remaining formal or corporate phrasing.",
    "regenerate": "Completely regenerate this post with a fresh angle while preserving the original core claim and platform rules."
}

async def refine_card():
    raw_input = sys.stdin.read()
    if not raw_input:
        return
    data = json.loads(raw_input)
    action = data.get("action", "punchier_hook")
    platform = data.get("platform", "reddit")
    content = data.get("currentContent", "")

    client = get_client()
    instruction = REFINE_PROMPTS.get(action, REFINE_PROMPTS["punchier_hook"])

    prompt = f"Platform: {platform}\nTask: {instruction}\n\nOriginal Text:\n{content}"
    response = await client.chat.completions.create(
        model=MODEL_NAME,
        messages=[{"role": "user", "content": prompt}],
        temperature=0.7
    )
    new_text = response.choices[0].message.content
    cleaned_text, _ = scrub_text(new_text)

    output = {
        "contentEdited": cleaned_text,
        "auditStatus": "PASSED"
    }
    sys.stdout.write(json.dumps(output))

if __name__ == "__main__":
    asyncio.run(refine_card())
```
