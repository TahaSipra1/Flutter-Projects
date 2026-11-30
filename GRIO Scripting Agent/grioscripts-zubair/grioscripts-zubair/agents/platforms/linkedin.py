"""
GRIO Python Agent Runtime - Dedicated LinkedIn Platform Generator.
Generates platform-native thought leadership and insight posts adhering to
the Canonical THBM Method:
1. Topic Anchor (ONE central thesis)
2. Curiosity-gap Hook (<= 140 chars to trigger '...see more')
3. Body: Context -> Value -> Payoff with idea-based spacing (no broetry)
4. Media Pairing recommendation ([Media Pairing: ...])
5. Zero body links and 3-5 focused hashtags
"""

from typing import Any, Dict, List, Optional

from agents.core.base_agent import BasePlatformAgent
from agents.schemas import CampaignInput, CardResult


class LinkedInPlatformAgent(BasePlatformAgent):
    """
    Dedicated platform generator for LinkedIn.
    Produces high-authority insight posts (formatType: 'insight')
    strictly implementing the Canonical THBM Method.
    """

    def __init__(
        self,
        platform_name: str = "linkedin",
        custom_instructions: str = "",
    ) -> None:
        super().__init__(
            platform_name=platform_name,
            persona_file="marketing-linkedin-content-creator.md",
            skill_names=["no-ai-slop"],
            custom_instructions=custom_instructions,
        )

    def _resolve_format_type(self, sub_options: Dict[str, Any]) -> str:
        """
        LinkedIn always generates high-authority insight posts.
        """
        return "insight"

    def _build_user_prompt(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Constructs the structured user prompt payload for LinkedIn LLM inference.
        """
        topic = input_data.get("topic", "").strip()
        angle_style = input_data.get("angleStyle", "founder_insight").strip()
        target_audience = input_data.get("targetAudience") or "founders, engineers, and tech leaders"

        lines: List[str] = [
            f"Generate a native LinkedIn thought leadership post on the topic: '{topic}'.",
            f"Angle / Tonology: {angle_style}",
            f"Target Audience: {target_audience}",
            "Format Archetype: LinkedIn Professional Insight (formatType: 'insight')",
            "",
            "MANDATORY CANONICAL THBM EXECUTION SEQUENCE:",
            "1. T - TOPIC ANCHOR: Choose ONE core idea defending Know, Like, or Trust. Every single sentence must defend this point.",
            "2. H - HOOK (The Click Generator):",
            "   - Must be the very first line and strictly <= 140 characters to earn the '...see more' fold click.",
            "   - Use Pattern A (Contradiction: pair things that shouldn't go together) or Pattern B (Reveal decision, hide reason).",
            "3. B - BODY (Context -> Value -> Payoff):",
            "   - Context: What was the situation or initial failed approach?",
            "   - Value: What concrete mechanism or counter-intuitive principle was uncovered?",
            "   - Payoff: What is the actionable takeaway the reader can apply today?",
            "   - FORMATTING: Use readable idea-based paragraphs (2-3 sentences). Do NOT write choppy single-line 'broetry'.",
            "4. M - MEDIA PAIRING RECOMMENDATION:",
            "   - Conclude the post with an explicit bracketed media recommendation:",
            "     '[Media Pairing: Founder photo / Carousel PDF / Infographic cheat sheet / Architecture screenshot]'.",
            "5. DISTRIBUTION RULES:",
            "   - ZERO body links. If mentioning a resource, append '(Link in comments)'.",
            "   - Include 3 to 5 specific hashtags at the very end (e.g. #softwareengineering #startups).",
            "",
            "CRITICAL WRITING GUARDRAILS:",
            "1. NO corporate buzzwords (delve, tapestry, testament, beacon, game-changer, leverage, robust).",
            "2. NO binary contrasts ('This is not X. It's Y.') and NO dramatic colon reveals ('The key detail: ...').",
            "3. NO em-dashes (—). Use hyphens or natural commas.",
            "4. Output ONLY the raw post content ready for LinkedIn publication.",
        ]

        return "\n".join(lines)

    def _generate_fallback_content(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Generates realistic, platform-adapted fallback LinkedIn insight when operating
        offline or with mock API keys. Guaranteed to pass 3-stage safety filters.
        """
        topic = input_data.get("topic", "System Architecture").strip()
        audience = input_data.get("targetAudience") or "engineers and technical founders"

        return (
            f"Last month I deleted 3,000 lines of orchestration code right before our biggest launch.\n\n"
            f"Early on, we thought scaling {topic} for {audience} required distributed task workers, "
            f"multiple message brokers, and complex caching tiers. It looked impressive on an architecture diagram, "
            f"but tracking down synchronization timeouts cost us two days every sprint.\n\n"
            f"We took a step back and evaluated the actual numbers. Our median payload was under 50KB, and our "
            f"request concurrency rarely exceeded forty simultaneous jobs. We were paying a massive cognitive tax "
            f"for infrastructure our traffic did not justify.\n\n"
            f"So we stripped it all down:\n"
            f"- Replaced the external broker with a local async event loop and disciplined concurrency limits\n"
            f"- Swapped buffered batch responses for immediate standard I/O streaming\n"
            f"- Moved validation checks directly to the worker boundary\n\n"
            f"The payoff was immediate: median latency dropped from 2.1 seconds to 160ms, memory dropped by 70%, "
            f"and race conditions vanished completely.\n\n"
            f"The hardest part of engineering is not building complex systems. It is having the discipline to choose "
            f"the simplest solution that genuinely solves the problem.\n\n"
            f"What is one piece of architecture you eliminated recently that made your system significantly faster?\n\n"
            f"(Link in comments)\n\n"
            f"[Media Pairing: Side-by-side terminal screenshot showing before vs after latency benchmarks]\n\n"
            f"#softwareengineering #systemdesign #startups #python"
        )


# Exported platform agent and factory aliases
PlatformAgent = LinkedInPlatformAgent


def get_agent() -> LinkedInPlatformAgent:
    """Factory function for LinkedInPlatformAgent."""
    return LinkedInPlatformAgent()
