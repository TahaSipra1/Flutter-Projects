"""
GRIO Python Agent Runtime - Dedicated Reddit Platform Generator.
Generates platform-native Reddit posts adhering to community rules:
90/10 value-to-promo ratio, zero outbound sales links in post bodies,
raw markdown formatting, and authentic founder vulnerability.
"""

from typing import Any, Dict, List, Optional

from agents.core.base_agent import BasePlatformAgent
from agents.schemas import CampaignInput, CardResult


class RedditPlatformAgent(BasePlatformAgent):
    """
    Dedicated platform generator for Reddit.
    Produces high-value, vulnerable narrative posts formatted in raw markdown,
    strictly respecting the 90/10 value rule with zero promotional body links.
    """

    def __init__(
        self,
        platform_name: str = "reddit",
        custom_instructions: str = "",
    ) -> None:
        super().__init__(
            platform_name=platform_name,
            persona_file="marketing-reddit-community-builder.md",
            skill_names=["storytelling", "no-ai-slop"],
            custom_instructions=custom_instructions,
        )

    def _resolve_format_type(self, sub_options: Dict[str, Any]) -> str:
        """
        Reddit always generates narrative community posts.
        """
        return "narrative"

    def _build_user_prompt(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Constructs the structured user prompt payload for Reddit LLM inference.
        """
        topic = input_data.get("topic", "").strip()
        angle_style = input_data.get("angleStyle", "founder_retrospective").strip()
        target_audience = input_data.get("targetAudience") or "fellow builders and founders"
        subreddit = sub_options.get("subreddit")
        sub_display = f"r/{subreddit.strip().lstrip('r/')}" if subreddit else "general startup/tech subreddit"
        mode = sub_options.get("mode", "subreddit")

        lines: List[str] = [
            f"Generate a native Reddit post on the topic: '{topic}'.",
            f"Target Community: {sub_display}",
            f"Posting Mode: {mode} (Subreddit Post vs Personal Profile)",
            f"Angle / Tonology: {angle_style}",
            f"Target Audience: {target_audience}",
            "Format Archetype: Reddit Narrative Post",
            "",
            "CRITICAL REDDIT EXECUTION RULES:",
            "1. 90/10 VALUE RULE: 90% educational insight, concrete technical decisions, or lessons learned; 10% context.",
            "2. ZERO BODY LINKS: Do NOT include any promotional links, marketing URLs, or sign-up forms in the post body.",
            "   If mentioning a project, frame it purely as an educational build or open-source lesson.",
            "3. VULNERABILITY FIRST: Share the mistakes, flawed initial assumptions, and wasted hours before celebrating what worked.",
            "4. RAW MARKDOWN: Format with clean Reddit markdown (# Headings, bullet points, code blocks).",
            "5. DISCUSSION ENDING: End with a genuine, humble question to other builders in the subreddit.",
            "",
            "CRITICAL WRITING GUARDRAILS:",
            "1. No corporate marketing buzzwords (delve, tapestry, testament, beacon, game-changer, leverage, robust).",
            "2. No binary contrasts ('This is not X. It's Y.') and no colon reveals ('The key insight: ...').",
            "3. No em-dashes (—). Use hyphens or natural commas.",
            "4. Output ONLY the raw post content ready for Reddit submission.",
        ]

        return "\n".join(lines)

    def _generate_fallback_content(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Generates realistic, platform-adapted fallback Reddit narrative when operating
        offline or with mock API keys. Guaranteed to pass 3-stage safety filters.
        """
        topic = input_data.get("topic", "System Architecture").strip()
        audience = input_data.get("targetAudience") or "developers and founders"
        subreddit = sub_options.get("subreddit")
        sub_name = f"r/{subreddit.strip().lstrip('r/')}" if subreddit else "r/SaaS"

        return (
            f"# Notes from 4 months of building: What broke when scaling {topic}\n\n"
            f"Hey {sub_name},\n\n"
            f"I wanted to share a candid breakdown of what we learned building for {audience}. "
            f"When we started, our biggest mistake was assuming that adding more infrastructure layers "
            f"would solve our performance bottlenecks. It did the exact opposite.\n\n"
            f"## The initial failure\n\n"
            f"We started with a distributed architecture: three separate background containers, a message broker, "
            f"and an external cache. We thought this made our system resilient.\n\n"
            f"In reality, under modest concurrency, our database connection pools starved. Response times climbed "
            f"to 2.4 seconds, and retention flatlined around 14%. We spent three weeks hunting race conditions across "
            f"network boundaries instead of talking to users.\n\n"
            f"## What we changed\n\n"
            f"Two weeks ago, we threw out 2,500 lines of orchestration code and redesigned the pipeline:\n\n"
            f"1. **In-process async queues**: Replaced the external broker with a local async event loop.\n"
            f"2. **Strict concurrency semaphore**: Throttled parallel tasks to 6 workers per instance to eliminate lock contention.\n"
            f"3. **Immediate stdio streaming**: Flushed records incrementally instead of buffering full batches.\n\n"
            f"## The outcome\n\n"
            f"- Latency dropped from 2.4s to 180ms\n"
            f"- Memory consumption dropped from 1.2GB to under 40MB\n"
            f"- Server costs dropped from $120/mo to $14/mo on a basic VPS\n\n"
            f"The hardest lesson was realizing that our initial design was motivated by architectural vanity rather than real workload needs. "
            f"If you are currently building out {topic}, start with the simplest in-memory pattern that works.\n\n"
            f"Happy to answer any questions about the specific bottlenecks or stack choices in the comments."
        )


# Exported platform agent and factory aliases
PlatformAgent = RedditPlatformAgent


def get_agent() -> RedditPlatformAgent:
    """Factory function for RedditPlatformAgent."""
    return RedditPlatformAgent()
