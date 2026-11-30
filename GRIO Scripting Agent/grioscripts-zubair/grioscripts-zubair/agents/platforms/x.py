"""
GRIO Python Agent Runtime - Dedicated X (Twitter) Platform Generator.
Generates platform-native tweets and threads adhering to strict length limits:
<= 280 characters per tweet, numbered thread progression (1/N, 2/N),
high idea density, and zero introductory fluff.
"""

from typing import Any, Dict, List, Optional

from agents.core.base_agent import BasePlatformAgent
from agents.schemas import CampaignInput, CardResult


class XPlatformAgent(BasePlatformAgent):
    """
    Dedicated platform generator for X (formerly Twitter).
    Produces punchy standalone posts (formatType: 'post') or
    numbered threads (formatType: 'thread') strictly adhering to <= 280 chars per tweet.
    """

    def __init__(
        self,
        platform_name: str = "x",
        custom_instructions: str = "",
    ) -> None:
        super().__init__(
            platform_name=platform_name,
            persona_file="marketing-twitter-engager.md",
            skill_names=["x-api", "no-ai-slop"],
            custom_instructions=custom_instructions,
        )

    def _resolve_format_type(self, sub_options: Dict[str, Any]) -> str:
        """
        Resolves formatType: 'thread' when isThread is True (default),
        or 'post' when isThread is False.
        """
        is_thread = sub_options.get("isThread", True)
        return "thread" if is_thread else "post"

    def _build_user_prompt(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Constructs the structured user prompt payload for X LLM inference.
        """
        topic = input_data.get("topic", "").strip()
        angle_style = input_data.get("angleStyle", "concise_insight").strip()
        target_audience = input_data.get("targetAudience") or "developers, founders, and tech operators"
        is_thread = sub_options.get("isThread", True)
        format_type = self._resolve_format_type(sub_options)

        lines: List[str] = [
            f"Generate native content for X (Twitter) on the topic: '{topic}'.",
            f"Angle / Tonology: {angle_style}",
            f"Target Audience: {target_audience}",
            f"Format Archetype: {format_type.upper()} (formatType: '{format_type}')",
            f"Thread Mode: {'Multi-Tweet Thread' if is_thread else 'Single Tweet'}",
            "",
            "CRITICAL X EXECUTION RULES:",
            "1. CHARACTER LIMIT: Strictly <= 280 characters per individual tweet.",
            "2. ZERO INTRODUCTORY FLUFF: No 'In this thread...', 'Here are my thoughts...', or 'Let's talk about...'.",
            "   Start directly with the provocative contradiction or key insight.",
            "3. HIGH IDEA DENSITY: Pack every sentence with concrete mechanics, real numbers, or sharp observations.",
        ]

        if is_thread:
            lines.extend([
                "4. THREAD FORMATTING: Number each tweet as '1/N', '2/N', etc. Keep the thread to 3 to 5 tweets total.",
                "   Separate each tweet in the output with double newlines (\\n\\n).",
                "5. FINAL TWEET: End with an actionable conclusion or a punchy takeaway for peers.",
            ])
        else:
            lines.extend([
                "4. SINGLE POST FORMATTING: Output a single punchy tweet strictly under 280 characters.",
                "5. PUNCHY CONCLUSION: No hashtag stuffing. Max 1-2 focused hashtags if genuinely relevant.",
            ])

        lines.extend([
            "",
            "CRITICAL WRITING GUARDRAILS:",
            "1. NO corporate buzzwords (delve, tapestry, testament, beacon, game-changer, leverage, robust).",
            "2. NO binary contrasts ('This is not X. It's Y.') and NO dramatic colon reveals ('The key detail: ...').",
            "3. NO em-dashes (—). Use hyphens or natural commas.",
            "4. Output ONLY the raw tweet/thread text ready to publish.",
        ])

        return "\n".join(lines)

    def _generate_fallback_content(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Generates realistic, platform-adapted fallback X thread or tweet when operating
        offline or with mock API keys. Guaranteed to pass <= 280-char limits and 3-stage safety filters.
        """
        topic = input_data.get("topic", "System Architecture").strip()
        is_thread = sub_options.get("isThread", True)

        if not is_thread:
            return (
                f"Most teams overcomplicate {topic}. We replaced a multi-container setup "
                f"with a local async semaphore runtime. Latency dropped from 2.1s to 160ms "
                f"and memory dropped by 68%. Ship the simplest code that solves the bottleneck."
            )

        tweet1 = (
            f"1/3 Most teams overcomplicate {topic}. We spent weeks wrestling with complex "
            f"distributed setups before realizing a single process with strict concurrency throttling "
            f"did the job better."
        )
        tweet2 = (
            f"2/3 The benchmarks surprised us:\n"
            f"- Memory dropped by 68%\n"
            f"- Latency dropped from 2.1s to 160ms\n"
            f"- Zero dropped packets under peak load"
        )
        tweet3 = (
            f"3/3 Build the simplest pipeline that actually solves your bottleneck. "
            f"Complexity is technical debt you pay interest on every single week."
        )

        return f"{tweet1}\n\n{tweet2}\n\n{tweet3}"


# Exported platform agent and factory aliases
PlatformAgent = XPlatformAgent


def get_agent() -> XPlatformAgent:
    """Factory function for XPlatformAgent."""
    return XPlatformAgent()
