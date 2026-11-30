"""
GRIO Python Agent Runtime - Base Platform Agent Interface.
Defines BasePlatformAgent which executes the async generate() contract,
orchestrates LLM invocation with graceful offline/mock fallback,
and filters all drafts through the 3-stage safety engine (evaluate_and_refine).
"""

import os
import re
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional, Union

from openai import AsyncOpenAI

from agents.config import MODEL_NAME, OPENAI_API_KEY
from agents.core.critic import evaluate_and_refine
from agents.core.loader import (
    PLATFORM_PERSONA_MAP,
    PLATFORM_SKILLS_MAP,
    compose_system_prompt,
    get_platform_system_prompt,
)
from agents.schemas import CampaignInput, CardResult


class BasePlatformAgent:
    """
    Universal persona-driven platform content generator.
    Dynamically loads agent personas and assigned skill rubrics at runtime,
    supports hot-reload without caching, and guarantees 3-stage anti-slop compliance.
    """

    def __init__(
        self,
        platform_name: str,
        persona_file: Optional[str] = None,
        skill_names: Optional[List[str]] = None,
        custom_instructions: str = "",
    ) -> None:
        self.platform_name = platform_name.strip().lower()
        self.persona_file = persona_file or PLATFORM_PERSONA_MAP.get(
            self.platform_name, f"marketing-{self.platform_name}-creator.md"
        )
        self.skill_names = (
            skill_names
            if skill_names is not None
            else PLATFORM_SKILLS_MAP.get(self.platform_name, ["no-ai-slop"])
        )
        self.custom_instructions = custom_instructions

    def get_system_prompt(self, sub_options: Optional[Dict[str, Any]] = None) -> str:
        """
        Dynamically constructs the platform system prompt by composing the base persona,
        assigned skills, and sub-option execution constraints on every call (hot-reloadable).
        """
        options_notes: List[str] = []
        if sub_options:
            if sub_options.get("subreddit"):
                options_notes.append(f"Target Subreddit: r/{sub_options['subreddit']}")
            if sub_options.get("mode"):
                options_notes.append(f"Format Mode: {sub_options['mode']}")
            if sub_options.get("isThread"):
                options_notes.append("Post Mode: Multi-segment numbered thread")
            if sub_options.get("isShort") is not None:
                duration_desc = "Short-form (<60s)" if sub_options["isShort"] else "Long-form (>3m)"
                options_notes.append(f"Video Duration Archetype: {duration_desc}")

        combined_custom = self.custom_instructions
        if options_notes:
            extra = "\n".join(options_notes)
            combined_custom = f"{combined_custom}\n\n[Active Configuration]:\n{extra}".strip()

        try:
            return compose_system_prompt(
                persona_name=self.persona_file,
                skill_names=self.skill_names,
                custom_instructions=combined_custom,
            )
        except Exception as exc:
            sys.stderr.write(
                f"[BaseAgent Warning] Failed to load persona '{self.persona_file}' ({exc}); "
                "falling back to generic platform prompt.\n"
            )
            return get_platform_system_prompt(self.platform_name, combined_custom)

    def _resolve_format_type(self, sub_options: Dict[str, Any]) -> str:
        """
        Resolves the format archetype string matching the platform and sub-options.
        """
        p = self.platform_name
        if p in ("x", "twitter"):
            return "thread" if sub_options.get("isThread", True) else "post"
        if p == "threads":
            return "conversation"
        if p in ("facebook", "fb"):
            return "community_post"
        if p == "linkedin":
            return "insight"
        if p == "medium":
            return "essay"
        if p == "quora":
            return "qa_answer"
        if p in ("product_hunt", "producthunt", "ph"):
            return "launch_directory"
        if p == "betalist":
            return "beta_pitch"
        if p in ("youtube", "tiktok", "instagram", "ig", "yt"):
            if sub_options.get("mode") == "carousel":
                return "carousel"
            return "video_script"
        if p in ("indie_hackers", "indiehackers"):
            return "growth_log"
        if p in ("hacker_news", "hackernews", "hn"):
            return "show_hn"
        return "narrative"

    def _build_user_prompt(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Constructs the structured user prompt payload for LLM inference.
        """
        topic = input_data.get("topic", "").strip()
        angle_style = input_data.get("angleStyle", "founder_story").strip()
        target_audience = input_data.get("targetAudience", "founders and engineers")
        format_type = self._resolve_format_type(sub_options)

        prompt_lines = [
            f"Generate a native, high-signal post for {self.platform_name.upper()}.",
            f"Topic / Subject: {topic}",
            f"Angle / Tonology: {angle_style}",
            f"Target Audience: {target_audience}",
            f"Target Format: {format_type}",
        ]

        if sub_options:
            prompt_lines.append(f"Sub-Options: {sub_options}")

        prompt_lines.extend([
            "",
            "CRITICAL WRITING GUARDRAILS:",
            "1. NO corporate buzzwords (delve, tapestry, testament, beacon, game-changer, leverage, robust).",
            "2. NO binary contrasts ('This is not X. It's Y.').",
            "3. NO dramatic colon reveals ('The key detail: ...').",
            "4. NO conversational throat-clearing preambles ('Here is a post...', 'Let's dive in').",
            "5. NO em-dashes (—). Use hyphens or natural commas.",
            "6. Output ONLY the raw post content ready for publication. Zero meta-commentary.",
        ])

        return "\n".join(prompt_lines)

    def _generate_fallback_content(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Generates realistic, platform-adapted fallback content when operating offline
        or with mock API keys. Guaranteed to pass 3-stage safety filters.
        """
        topic = input_data.get("topic", "System Architecture").strip()
        angle = input_data.get("angleStyle", "founder_story").strip()
        audience = input_data.get("targetAudience") or "developers and founders"
        p = self.platform_name

        if p in ("reddit", "subreddits"):
            sub = sub_options.get("subreddit", "SaaS")
            return (
                f"# Notes from building: {topic}\n\n"
                f"I spent the last 4 months building for {audience}. Our early assumption was that speed mattered "
                f"more than workflow ergonomics, but user retention flatlined at 14%.\n\n"
                f"We threw out 3,000 lines of orchestration logic and rebuilt the ingestion pipeline using a lean "
                f"async queue. Latency dropped from 2.4s to 180ms, and retention stabilized at 41%.\n\n"
                f"The hardest part was acknowledging our initial architecture was overcomplicated. "
                f"If you are tackling {topic}, keep your state transitions boring and test the failure paths first.\n\n"
                f"Happy to answer questions about the specific stack choices in the comments."
            )

        if p in ("hacker_news", "hackernews", "hn"):
            return (
                f"# Show HN: A lean runtime for {topic}\n\n"
                f"We needed a deterministic way to process {topic} without relying on bloated abstractions or "
                f"unreliable external workers. We built a minimal async orchestrator with strict concurrency controls.\n\n"
                f"How it works:\n"
                f"1. Spawns tasks with fixed concurrency throttling to prevent API rate limits.\n"
                f"2. Uses a 3-stage validation pipeline for lexical filtering and platform policy enforcement.\n"
                f"3. Emits single-line NDJSON records over stdio with immediate buffer flushing.\n\n"
                f"Benchmarks:\n"
                f"- Cold start: 42ms\n"
                f"- Memory footprint under load: ~38MB across 14 workers\n"
                f"- Failure recovery: Isolated per-worker error boundaries\n\n"
                f"The implementation is open source. Feedback on the error boundary design is very welcome."
            )

        if p in ("x", "twitter"):
            return (
                f"1/3 Most teams overcomplicate {topic}. We spent weeks wrestling with complex distributed setups "
                f"before realizing a single process with strict concurrency throttling did the job better.\n\n"
                f"2/3 The results spoke for themselves:\n"
                f"- Memory dropped by 65%\n"
                f"- Zero dropped packets under peak load\n"
                f"- 180ms average end-to-end latency\n\n"
                f"3/3 Build the simplest pipeline that actually solves the bottleneck. Complexity is technical debt "
                f"you pay interest on every single week."
            )

        if p == "threads":
            return (
                f"A quick lesson from shipping {topic} for {audience}:\n\n"
                f"When you build a product, your first architecture draft will almost certainly have too many moving parts. "
                f"We cut half our worker services and moved to a streamlined async pipeline.\n\n"
                f"The difference was immediate. Zero synchronization bugs and deploy times dropped under 2 minutes. "
                f"What is one piece of complexity you cut recently that made everything faster?"
            )

        if p == "linkedin":
            return (
                f"Why we deleted half our codebase while scaling {topic}.\n\n"
                f"Early on, we thought we needed microservices and complex message queues to handle content delivery "
                f"for {audience}. It looked impressive on an architecture diagram, but debugging race conditions cost us "
                f"three days every sprint.\n\n"
                f"Last month, we made the call to simplify:\n"
                f"- Replaced distributed workers with a local async semaphore runtime\n"
                f"- Enforced strict single-line NDJSON streaming over standard I/O\n"
                f"- Automated policy enforcement directly at the edge\n\n"
                f"Outcome: Infrastructure spend dropped 40%, and customer-reported latency issues went to zero.\n\n"
                f"The best engineering decision is often the code you decide not to write.\n\n"
                f"[Media Pairing: Side-by-side terminal screenshot showing clean concurrent worker logs]"
            )

        if p in ("indie_hackers", "indiehackers"):
            return (
                f"# How we hit our first real traction with {topic}\n\n"
                f"Raw numbers from our last milestone:\n"
                f"- Days to ship: 28\n"
                f"- Beta signups: 340 founders\n"
                f"- Server cost: $14/mo on a single VPS\n\n"
                f"What failed first: We initially pitched this as a broad content platform. Nobody cared. "
                f"Conversion was 1.2%.\n\n"
                f"What worked: We repositioned specifically around {angle} for {audience}. We promised zero synthetic "
                f"fluff and verified platform compliance. Conversion jumped to 9.8%.\n\n"
                f"To fellow solo builders: How did you find your sharpest positioning hook?"
            )

        if p in ("youtube", "yt"):
            return (
                f"# YouTube Script: The Truth About {topic}\n\n"
                f"[0:00 - Hook]\n"
                f"Visual: Close up on terminal output showing high throughput logs.\n"
                f"Audio (Spoken): Stop overcomplicating your pipeline. Here is how we handled {topic} with zero bloat.\n\n"
                f"[0:15 - The Core Problem]\n"
                f"Visual: Screen recording of messy multi-container config.\n"
                f"Audio: Most guides tell you to install five different services before you even have your first user.\n\n"
                f"[0:45 - The Architecture]\n"
                f"Visual: Code walkthrough highlighting the async concurrency semaphore.\n"
                f"Audio: Here is the exact async loop we used. Notice how each platform task runs in its own boundary.\n\n"
                f"[1:30 - Key Takeaway]\n"
                f"Visual: Graph comparing memory usage.\n"
                f"Audio: Keep your core loop lean, verify outputs at each step, and ship early."
            )

        if p in ("tiktok", "instagram", "ig"):
            return (
                f"[0:00 - Scroll-Stopping Hook]\n"
                f"Visual: Rapid split-screen comparing 100 lines of messy code vs 10 lines of clean async logic.\n"
                f"Audio (Spoken): Here is the exact mistake almost every dev makes when building {topic}.\n\n"
                f"[0:05 - The Stakes]\n"
                f"Audio: You think you need a massive stack, but it actually slows your app to a crawl.\n\n"
                f"[0:18 - The Solution]\n"
                f"Visual: Zoom in on the clean terminal output.\n"
                f"Audio: We replaced our whole worker farm with one simple async semaphore. Runs in 40ms.\n\n"
                f"[0:35 - CTA]\n"
                f"Audio: Drop a comment if you want the breakdown of the 3-stage validation engine."
            )

        if p in ("product_hunt", "betalist", "ph"):
            return (
                f"**Tagline**: The platform-native, anti-slop content engine for {audience}.\n\n"
                f"**Maker Comment**:\n"
                f"Hey everyone! We built GRIO to solve one frustrating problem: generic AI content that sounds like "
                f"a corporate marketing brochure. GRIO runs across 14 networks simultaneously, enforcing strict "
                f"platform formatting rules and scrubbing corporate clichés before anything gets published.\n\n"
                f"Key Highlights:\n"
                f"- 14 platform-specific personas with dynamic hot-reload\n"
                f"- Real-time 3-stage safety filtering\n"
                f"- Sub-second progressive card generation\n\n"
                f"We would love your feedback on our architecture and platform formatting."
            )

        # Universal fallback for medium, quora, facebook, etc.
        return (
            f"# Reflections on {topic}\n\n"
            f"When building for {audience}, the hardest lesson was recognizing when our tooling got in the way "
            f"of the message. We shifted our approach to focus on concrete mechanics and transparent trade-offs.\n\n"
            f"By eliminating superficial marketing rhetoric and focusing on demonstrable facts, engagement "
            f"increased significantly across every platform channel.\n\n"
            f"Key takeaway: Respect your reader's time by leading with substance rather than setup."
        )

    async def generate(
        self,
        client: AsyncOpenAI,
        input_data: Union[CampaignInput, Dict[str, Any]],
        sub_options: Optional[Dict[str, Any]] = None,
    ) -> CardResult:
        """
        Executes the async platform content generation contract:
        1. Compiles dynamic system and user prompts.
        2. Calls OpenAI-compatible LLM endpoint (or executes high-signal fallback if offline).
        3. Passes generated raw text through the 3-stage anti-slop engine (evaluate_and_refine).
        4. Packages and returns validated Pydantic CardResult.
        """
        sub_options = sub_options or {}
        input_dict = (
            input_data.model_dump()
            if isinstance(input_data, CampaignInput)
            else dict(input_data)
        )

        format_type = self._resolve_format_type(sub_options)
        system_prompt = self.get_system_prompt(sub_options)
        user_prompt = self._build_user_prompt(input_dict, sub_options)

        raw_content: str = ""
        is_mock_env = not OPENAI_API_KEY or OPENAI_API_KEY.startswith("sk-dummy")

        if not is_mock_env:
            try:
                response = await client.chat.completions.create(
                    model=MODEL_NAME,
                    messages=[
                        {"role": "system", "content": system_prompt},
                        {"role": "user", "content": user_prompt},
                    ],
                    temperature=0.7,
                )
                raw_content = response.choices[0].message.content or ""
            except Exception as api_err:
                sys.stderr.write(
                    f"[BaseAgent Warning] LLM call failed for platform '{self.platform_name}' ({api_err}); "
                    "falling back to platform-native template generator.\n"
                )
                raw_content = self._generate_fallback_content(input_dict, sub_options)
        else:
            raw_content = self._generate_fallback_content(input_dict, sub_options)

        # Pass through the 3-Stage Anti-Slop & Quality Safety Engine
        cleaned_content, audit_status, audit_logs = await evaluate_and_refine(
            platform=self.platform_name,
            content=raw_content,
        )

        audit_log_str = (
            "\n".join(audit_logs)
            if isinstance(audit_logs, list)
            else str(audit_logs or "")
        )

        return CardResult(
            type="card",
            platform=self.platform_name,
            formatType=format_type,
            content=cleaned_content,
            auditStatus=audit_status,
            auditLogs=audit_log_str if audit_log_str else None,
            charCount=len(cleaned_content),
        )
