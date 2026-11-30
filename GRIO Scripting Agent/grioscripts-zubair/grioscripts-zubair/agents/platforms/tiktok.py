"""
GRIO Python Agent Runtime - Dedicated TikTok Platform Generator.
Generates high-tempo short-form vertical video scripts optimized for TikTok.
Enforces 0-3s pattern interrupts, fast voiceover pacing, on-screen text [OST] cues,
and seamless loop calls-to-action.
"""

from typing import Any, Dict, List, Optional

from agents.core.base_agent import BasePlatformAgent
from agents.schemas import CampaignInput, CardResult


class TikTokPlatformAgent(BasePlatformAgent):
    """
    Dedicated platform generator for TikTok.
    Specializes in fast-paced vertical video scripts featuring scroll-stopping
    pattern interrupts, spoken dialogue, on-screen text overlays, and loop CTAs.
    """

    def __init__(
        self,
        platform_name: str = "tiktok",
        custom_instructions: str = "",
    ) -> None:
        super().__init__(
            platform_name=platform_name,
            persona_file="marketing-tiktok-strategist.md",
            skill_names=["video-scripting", "no-ai-slop"],
            custom_instructions=custom_instructions,
        )

    def _resolve_format_type(self, sub_options: Dict[str, Any]) -> str:
        """
        TikTok always generates short-form video scripts.
        """
        return "video_script"

    def _build_user_prompt(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Constructs the structured user prompt payload for TikTok LLM inference.
        """
        topic = input_data.get("topic", "").strip()
        angle_style = input_data.get("angleStyle", "viral_breakdown").strip()
        target_audience = input_data.get("targetAudience") or "tech enthusiasts and builders"

        lines: List[str] = [
            f"Generate a viral, high-retention TikTok script on the topic: '{topic}'.",
            f"Angle / Tonology: {angle_style}",
            f"Target Audience: {target_audience}",
            "Format Archetype: TikTok Short Video Script (<60s vertical format)",
            "",
            "MANDATORY TIKTOK VIDEO SCRIPT STRUCTURE:",
            "1. [0:00 - 0:03] SCROLL-STOPPING HOOK: Unconventional claim, mistake, or visual surprise.",
            "   - Visual Direction: [Split-screen, rapid cut, facial reaction, terminal highlight]",
            "   - On-Screen Text (OST): \"Bold 3-5 word hook overlay\"",
            "   - Audio (Spoken): \"Punchy conversational opening line...\"",
            "2. [0:03 - 0:08] LOCK IN: Raise stakes or establish why this changes their current setup.",
            "   - On-Screen Text (OST): \"...\"",
            "   - Audio (Spoken): \"...\"",
            "3. [0:08 - 0:24] BODY BLOCK 1: Breakdown the core mistake or surprising architecture fact.",
            "   - Visual Direction: [Fast B-roll / screen record]",
            "   - Audio (Spoken): \"...\"",
            "4. [0:24 - 0:30] REHOOK: Quick twist or counter-intuitive insight before drop-off.",
            "   - Audio (Spoken): \"...\"",
            "5. [0:30 - 0:45] BODY BLOCK 2 & PAYOFF: Concrete solution with numbers or practical code takeaway.",
            "   - Visual Direction: [...]",
            "   - Audio (Spoken): \"...\"",
            "6. [0:45 - 0:52] SEAMLESS LOOP CTA: The final spoken line must naturally flow back into the opening hook sentence, plus an aligned comment keyword ask.",
            "   - Audio (Spoken): \"Comment [KEYWORD] for the script, because... [leads back to hook]\"",
            "",
            "HASHTAGS:",
            "Append 5-7 targeted hashtags (#TechTok, #Coding, #Startup, etc.) at the end.",
            "",
            "CRITICAL WRITING GUARDRAILS:",
            "1. Write for RAPID SPOKEN DELIVERY. Short, punchy sentences.",
            "2. Zero corporate buzzwords (delve, tapestry, testament, beacon, game-changer, leverage, robust).",
            "3. Zero binary contrasts ('This is not X. It's Y.') and zero colon reveals ('The best part: ...').",
            "4. Zero em-dashes (—). Use hyphens or natural commas.",
            "5. Output ONLY the raw TikTok script ready for recording.",
        ]

        return "\n".join(lines)

    def _generate_fallback_content(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Generates realistic, platform-adapted fallback TikTok script when operating
        offline or with mock API keys. Guaranteed to pass 3-stage safety filters.
        """
        topic = input_data.get("topic", "Code Architecture").strip()
        audience = input_data.get("targetAudience") or "developers and founders"

        return (
            f"# TikTok Script: Why Your {topic} Is Overengineered\n\n"
            f"[0:00 - 0:03] HOOK (Scroll-Stopping Pattern Interrupt)\n"
            f"Visual Direction: Split screen. Left side shows 20 complex Docker containers, right side shows one clean 50-line Python script.\n"
            f"On-Screen Text (OST): \"Delete this from your stack\"\n"
            f"Audio (Spoken): If your {topic} takes more than three files to run, you got scammed by enterprise tutorials.\n\n"
            f"[0:03 - 0:08] LOCK IN\n"
            f"Visual Direction: Creator zooms in on terminal showing 180ms response time.\n"
            f"On-Screen Text (OST): \"180ms vs 2.4s\"\n"
            f"Audio (Spoken): We cut three separate worker services last Tuesday, and our app ran 10 times faster.\n\n"
            f"[0:08 - 0:24] BODY BLOCK 1\n"
            f"Visual Direction: Pointing at screen showing bloated dependency tree.\n"
            f"Audio (Spoken): Most devs think they need message queues and distributed workers on day one. But every container you add eats memory and creates synchronization bugs when traffic spikes.\n\n"
            f"[0:24 - 0:30] REHOOK\n"
            f"Visual Direction: Fast whip-pan to terminal code editor.\n"
            f"On-Screen Text (OST): \"The 6-line fix\"\n"
            f"Audio (Spoken): Here is what actually happened when we replaced the queue with a local async semaphore.\n\n"
            f"[0:30 - 0:45] BODY BLOCK 2 & PAYOFF\n"
            f"Visual Direction: Highlight clean async concurrency loop.\n"
            f"Audio (Spoken): Memory dropped from 1.2 gigabytes to 38 megabytes. We handled 10,000 requests without a single timeout or dropped buffer.\n\n"
            f"[0:45 - 0:52] SEAMLESS LOOP CTA\n"
            f"Visual Direction: Creator looks into camera and taps screen.\n"
            f"On-Screen Text (OST): \"Comment PIPELINE for repo\"\n"
            f"Audio (Spoken): Drop a comment with PIPELINE and I will DM you the exact code template, because...\n\n"
            f"#TechTok #SoftwareEngineer #CodingLife #WebDevelopment #Python #StartupHacks"
        )


# Exported platform agent and factory aliases
PlatformAgent = TikTokPlatformAgent


def get_agent() -> TikTokPlatformAgent:
    """Factory function for TikTokPlatformAgent."""
    return TikTokPlatformAgent()
