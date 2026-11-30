"""
GRIO Python Agent Runtime - Dedicated Facebook Platform Generator.
Generates community discussion posts tailored for niche Facebook Groups:
mobile scannability with 1-2 sentences per paragraph, zero outbound body links,
first-comment link reminder, and conversational comment-invitation endings.
"""

from typing import Any, Dict, List, Optional

from agents.core.base_agent import BasePlatformAgent
from agents.schemas import CampaignInput, CardResult


class FacebookPlatformAgent(BasePlatformAgent):
    """
    Dedicated platform generator for Facebook Groups and Community Pages.
    Produces high-engagement discussion posts (formatType: 'community_post')
    formatted specifically for mobile scannability and group admin compliance.
    """

    def __init__(
        self,
        platform_name: str = "facebook",
        custom_instructions: str = "",
    ) -> None:
        super().__init__(
            platform_name=platform_name,
            persona_file="marketing-facebook-community-strategist.md",
            skill_names=["storytelling", "no-ai-slop"],
            custom_instructions=custom_instructions,
        )

    def _resolve_format_type(self, sub_options: Dict[str, Any]) -> str:
        """
        Facebook always generates mobile-optimized community discussion posts.
        """
        return "community_post"

    def _build_user_prompt(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Constructs the structured user prompt payload for Facebook LLM inference.
        """
        topic = input_data.get("topic", "").strip()
        angle_style = input_data.get("angleStyle", "founder_journey").strip()
        target_audience = input_data.get("targetAudience") or "SaaS founders, creators, and online operators"

        lines: List[str] = [
            f"Generate a native Facebook Group discussion post on the topic: '{topic}'.",
            f"Angle / Tonology: {angle_style}",
            f"Target Audience: {target_audience}",
            "Format Archetype: Facebook Community Post (formatType: 'community_post')",
            "",
            "CRITICAL FACEBOOK EXECUTION RULES:",
            "1. MOBILE SCANNABILITY: Exactly 1 to 2 sentences per paragraph. Use generous blank line breaks between paragraphs so it reads cleanly on mobile screens.",
            "2. ZERO BODY LINKS: Do NOT put any outbound URLs or product links in the post copy. Facebook penalizes reach heavily for outbound links.",
            "   Add a polite note near the end: '(Link in first comment for anyone curious)'.",
            "3. 90/10 VALUE RULE: 90% honest breakdown, struggle, or practical insight. The product should only serve as the backdrop.",
            "4. COMMENT INVITATION: End with a specific, approachable question that prompts group members to share their own experiences or opinions in the comments.",
            "",
            "CRITICAL WRITING GUARDRAILS:",
            "1. NO corporate marketing buzzwords (delve, tapestry, testament, beacon, game-changer, leverage, robust).",
            "2. NO binary contrasts ('This is not X. It's Y.') and NO dramatic colon reveals ('The key detail: ...').",
            "3. NO em-dashes (—). Use hyphens or natural commas.",
            "4. Output ONLY the raw post content ready for Facebook Group posting.",
        ]

        return "\n".join(lines)

    def _generate_fallback_content(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Generates realistic, platform-adapted fallback Facebook community post when operating
        offline or with mock API keys. Guaranteed to pass 1-2 sentence paragraph rules and 3-stage safety filters.
        """
        topic = input_data.get("topic", "System Architecture").strip()
        audience = input_data.get("targetAudience") or "members in this group"

        return (
            f"Three months ago I was convinced our backend was going to crash our entire launch.\n\n"
            f"We had built out a complicated pipeline for {topic}, thinking we needed enterprise tooling right from day one.\n\n"
            f"Under our first small wave of users, memory spiked to 90% and tasks timed out. We spent weeks debugging distributed network calls instead of talking to customers.\n\n"
            f"Last month we finally decided to simplify the entire architecture.\n\n"
            f"We removed three separate background containers and moved to a single async process with strict concurrency throttling.\n\n"
            f"Latency dropped from 2.2 seconds to 170ms, and our monthly server bill dropped by half.\n\n"
            f"The biggest lesson for us was that simplicity is an intentional discipline, not a shortcut.\n\n"
            f"Curious how other solo builders and operators in this group handle background task limits without blowing up infrastructure costs?\n\n"
            f"(Link in first comment for anyone curious)"
        )


# Exported platform agent and factory aliases
PlatformAgent = FacebookPlatformAgent


def get_agent() -> FacebookPlatformAgent:
    """Factory function for FacebookPlatformAgent."""
    return FacebookPlatformAgent()
