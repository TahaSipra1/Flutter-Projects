"""
GRIO Python Agent Runtime - Dedicated BetaList Platform Generator.
Generates early-stage startup directory submission copy adhering to BetaList standards:
1. Value proposition summary
2. Target early adopter profile
3. Core pain point & solution breakdown
4. Call for early testers with clear beta access invitation
"""

from typing import Any, Dict, List, Optional

from agents.core.base_agent import BasePlatformAgent
from agents.schemas import CampaignInput, CardResult


class BetaListPlatformAgent(BasePlatformAgent):
    """
    Dedicated platform generator for BetaList.
    Produces early-stage directory pitch copy (formatType: 'beta_pitch')
    tailored for attracting tech-savvy early adopters and beta testers.
    """

    def __init__(
        self,
        platform_name: str = "betalist",
        custom_instructions: str = "",
    ) -> None:
        super().__init__(
            platform_name=platform_name,
            persona_file="marketing-growth-hacker.md",
            skill_names=["marketing-campaign", "no-ai-slop"],
            custom_instructions=custom_instructions,
        )

    def _resolve_format_type(self, sub_options: Dict[str, Any]) -> str:
        """
        BetaList always generates early-stage beta pitch copy.
        """
        return "beta_pitch"

    def _build_user_prompt(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Constructs the structured user prompt payload for BetaList LLM inference.
        """
        topic = input_data.get("topic", "").strip()
        angle_style = input_data.get("angleStyle", "early_stage_pitch").strip()
        target_audience = input_data.get("targetAudience") or "early adopters, startup builders, and tech enthusiasts"

        lines: List[str] = [
            f"Generate a native BetaList directory submission pitch for: '{topic}'.",
            f"Angle / Tonology: {angle_style}",
            f"Target Audience: {target_audience}",
            "Format Archetype: BetaList Pitch (formatType: 'beta_pitch')",
            "",
            "CRITICAL BETALIST EXECUTION RULES:",
            "1. VALUE PROPOSITION SUMMARY: Open with a clear, one-sentence value proposition explaining exactly what the product does.",
            "2. TARGET EARLY ADOPTER PROFILE: Define who should join the private beta (e.g. solo technical founders, bootstrap operators).",
            "3. CORE PAIN & SOLUTION: Contrast the tedious current manual process against the streamlined workflow this tool introduces.",
            "4. CALL FOR EARLY TESTERS: A direct invitation for early adopters to test the private beta and provide critical product feedback.",
            "5. NO MARKETING CLICHÉS: Speak directly to curious builders. No inflated claims or corporate puffery.",
            "",
            "CRITICAL WRITING GUARDRAILS:",
            "1. NO corporate buzzwords (delve, tapestry, testament, beacon, game-changer, revolutionary, cutting-edge, leverage, robust).",
            "2. NO binary contrasts ('This is not X. It's Y.') and NO dramatic colon reveals ('The key detail: ...').",
            "3. NO em-dashes (—). Use hyphens or natural commas.",
            "4. Output ONLY the raw structured BetaList submission copy.",
        ]

        return "\n".join(lines)

    def _generate_fallback_content(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Generates realistic, platform-adapted fallback BetaList submission copy when operating
        offline or with mock API keys. Guaranteed to pass 3-stage safety filters.
        """
        topic = input_data.get("topic", "GRIO Content Engine").strip()
        audience = input_data.get("targetAudience") or "solo founders and indie builders"

        return (
            f"### Value Proposition\n"
            f"{topic} is an automated content runtime that generates platform-native, anti-slop marketing copy "
            f"across 14 online networks simultaneously.\n\n"
            f"### Target Early Adopter Profile\n"
            f"Built specifically for {audience} who need to maintain an active, high-signal presence across multiple "
            f"developer and business communities without spending four hours every day re-writing posts.\n\n"
            f"### The Problem\n"
            f"Founders today face a difficult choice: spend hours manually adapting technical lessons for Reddit, "
            f"X, Hacker News, and LinkedIn, or use generic AI tools that output buzzword-heavy copy that damages their reputation.\n\n"
            f"### The Solution\n"
            f"Our engine uses dynamic persona loading and a 3-stage anti-slop verification pipeline. Every generated card "
            f"strictly conforms to platform community norms: zero promotional body links on Reddit, canonical THBM structure "
            f"on LinkedIn, and strict 280-character boundaries on X.\n\n"
            f"### Call for Early Testers\n"
            f"We are inviting an initial cohort of 50 beta users to test our multi-platform generation engine and help us refine "
            f"our community prompts. If you are actively shipping a product and want feedback-driven content distribution, "
            f"join our early beta and share your workflow insights with our team."
        )


# Exported platform agent and factory aliases
PlatformAgent = BetaListPlatformAgent


def get_agent() -> BetaListPlatformAgent:
    """Factory function for BetaListPlatformAgent."""
    return BetaListPlatformAgent()
