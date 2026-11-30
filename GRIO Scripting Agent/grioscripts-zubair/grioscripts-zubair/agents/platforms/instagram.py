"""
GRIO Python Agent Runtime - Dedicated Instagram Platform Generator.
Generates aesthetic Instagram content:
1. Instagram Reels (formatType: 'video_script') with visual/audio directions.
2. 6-Slide Carousels (formatType: 'carousel') with structured slide narratives and aesthetic captions.
"""

from typing import Any, Dict, List, Optional

from agents.core.base_agent import BasePlatformAgent
from agents.schemas import CampaignInput, CardResult


class InstagramPlatformAgent(BasePlatformAgent):
    """
    Dedicated platform generator for Instagram.
    Supports Instagram Reels video scripts with aesthetic visual direction and
    6-slide educational carousels with accompanying caption copy.
    """

    def __init__(
        self,
        platform_name: str = "instagram",
        custom_instructions: str = "",
    ) -> None:
        super().__init__(
            platform_name=platform_name,
            persona_file="marketing-instagram-curator.md",
            skill_names=["video-scripting", "no-ai-slop"],
            custom_instructions=custom_instructions,
        )

    def _resolve_format_type(self, sub_options: Dict[str, Any]) -> str:
        """
        Resolves 'carousel' if mode is carousel, otherwise defaults to 'video_script' for Reels.
        """
        mode = str(sub_options.get("mode", "reel")).strip().lower()
        if mode == "carousel":
            return "carousel"
        return "video_script"

    def _build_user_prompt(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Constructs the structured user prompt payload for Instagram LLM inference.
        """
        topic = input_data.get("topic", "").strip()
        angle_style = input_data.get("angleStyle", "aesthetic_breakdown").strip()
        target_audience = input_data.get("targetAudience") or "creators and designers"
        format_type = self._resolve_format_type(sub_options)

        lines: List[str] = [
            f"Generate high-engagement Instagram content on the topic: '{topic}'.",
            f"Angle / Tonology: {angle_style}",
            f"Target Audience: {target_audience}",
            f"Format Archetype: {'6-Slide Carousel Narrative' if format_type == 'carousel' else 'Instagram Reel Script'}",
            "",
        ]

        if format_type == "carousel":
            lines.extend([
                "MANDATORY 6-SLIDE CAROUSEL STRUCTURE:",
                "Slide 1 [Cover]: High-contrast headline, subtitle hook, and clean minimalist aesthetic direction.",
                "Slide 2 [The Mistake/Context]: The common misconception or invisible bottleneck.",
                "Slide 3 [The Shift]: The counter-intuitive realization or mindset shift.",
                "Slide 4 [The Framework/Breakdown]: Concrete 3-step mechanism or visual architecture.",
                "Slide 5 [The Receipts/Results]: Metric comparison, speed gain, or real before/after proof.",
                "Slide 6 [The Actionable Summary]: 2-line takeaway summary + 'Save this post for reference' CTA.",
                "",
                "AESTHETIC CAPTION COPY:",
                "- Hook sentence with line break",
                "- 2-3 readable paragraph blocks explaining context",
                "- Call to action (Save/Share)",
                "- 3-5 curated, relevant hashtags (e.g. #SystemDesign #TechCurator #IndieDev)",
            ])
        else:
            lines.extend([
                "MANDATORY INSTAGRAM REEL STRUCTURE:",
                "1. [0:00 - 0:03] HOOK: Visual pattern interrupt and scroll-stopping audio hook.",
                "   - Visual Direction: [Framing, lighting, camera movement, screen recording]",
                "   - Audio Direction: [Trending ambient/lo-fi audio recommendation + spoken voiceover]",
                "   - On-Screen Text (OST): \"Aesthetic bold overlay\"",
                "2. [0:03 - 0:08] LOCK IN: Establish why this saves hours or simplifies their setup.",
                "3. [0:08 - 0:24] BODY BLOCK 1: Visual breakdown of the problem.",
                "4. [0:24 - 0:38] BODY BLOCK 2: Demonstration of the clean solution.",
                "5. [0:38 - 0:45] OUTRO & CTA: Clear keyword comment or profile follow ask.",
                "",
                "AESTHETIC CAPTION COPY:",
                "- Clean spacing with mobile line breaks",
                "- 3-5 curated hashtags at the bottom",
            ])

        lines.extend([
            "",
            "CRITICAL WRITING GUARDRAILS:",
            "1. Focus on VISUAL COHESION and clean typography.",
            "2. Zero corporate buzzwords (delve, tapestry, testament, beacon, game-changer, leverage, robust).",
            "3. Zero binary contrasts ('This is not X. It's Y.') and zero colon reveals ('The best part: ...').",
            "4. Zero em-dashes (—). Use hyphens or natural commas.",
            "5. Output ONLY the raw post content ready for publishing.",
        ])

        return "\n".join(lines)

    def _generate_fallback_content(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Generates realistic, platform-adapted fallback Instagram content when operating
        offline or with mock API keys. Guaranteed to pass 3-stage safety filters.
        """
        topic = input_data.get("topic", "Minimal Workflow Design").strip()
        audience = input_data.get("targetAudience") or "creators and developers"
        format_type = self._resolve_format_type(sub_options)

        if format_type == "carousel":
            return (
                f"# Instagram Carousel: 6 Lessons from Scaling {topic}\n\n"
                f"### Slide 1 [Cover]\n"
                f"Visual: Dark slate background, bold white typography with emerald accent.\n"
                f"Headline: Why your {topic} architecture is slowing you down\n"
                f"Subtitle: The 6 decisions we made to cut latency by 85%\n\n"
                f"### Slide 2 [The Bottleneck]\n"
                f"Visual: Diagram showing 4 bloated worker layers.\n"
                f"Text: Most teams add external message brokers before having 1,000 active users. "
                f"Every network hop adds latency and synchronization overhead.\n\n"
                f"### Slide 3 [The Realization]\n"
                f"Visual: Bold quote callout in centered typography.\n"
                f"Text: You do not need distributed workers until a single process maxes out its core capacity. "
                f"Simplicity is a performance multiplier.\n\n"
                f"### Slide 4 [The Lean Redesign]\n"
                f"Visual: Clean 3-box pipeline showing Ingestion -> Async Semaphore -> Immediate Flush.\n"
                f"Text: Step 1: Local async queues\n"
                f"Step 2: Concurrency throttle of 6 workers\n"
                f"Step 3: Unbuffered stdio streaming\n\n"
                f"### Slide 5 [The Receipts]\n"
                f"Visual: Side-by-side metric comparison card.\n"
                f"Text: Cold start: 42ms (down from 1.8s)\n"
                f"Memory: 38MB total footprint\n"
                f"Monthly server bill: $14 total\n\n"
                f"### Slide 6 [Actionable Summary]\n"
                f"Visual: Minimal checklist icon.\n"
                f"Text: Start with the simplest pattern that works. Eliminate speculative abstractions. "
                f"Save this post to reference during your next refactor.\n\n"
                f"---\n"
                f"**Caption**:\n\n"
                f"The best engineering decision is often the container you decide not to deploy.\n\n"
                f"When building for {audience}, we spent weeks debugging distributed race conditions "
                f"before realizing a single process handled the throughput cleanly.\n\n"
                f"Swipe through for the 6-slide breakdown of how we simplified our architecture.\n\n"
                f"Save this post for your next architecture review.\n\n"
                f"#SystemDesign #SoftwareArchitecture #IndieBuilder #TechStacks #CleanCode"
            )

        # Reels Video Script
        return (
            f"# Instagram Reel: Rethinking {topic}\n\n"
            f"[0:00 - 0:03] HOOK\n"
            f"Visual Direction: Clean aesthetic desk setup, camera focuses on ultrawide monitor displaying minimal terminal logs.\n"
            f"Audio Direction: Low-tempo ambient synth bed. Spoken voiceover.\n"
            f"On-Screen Text (OST): \"The architecture trap\"\n"
            f"Audio (Spoken): Stop building {topic} like you have 50 engineers on call.\n\n"
            f"[0:03 - 0:08] LOCK IN\n"
            f"Visual Direction: Quick cut to a minimal code editor with clean dark mode theme.\n"
            f"On-Screen Text (OST): \"Keep it boring\"\n"
            f"Audio (Spoken): We stripped out three background queues, and our end-to-end latency dropped by 80%.\n\n"
            f"[0:08 - 0:24] BODY BLOCK 1\n"
            f"Visual Direction: Smooth pan across code showing localized async semaphore.\n"
            f"Audio (Spoken): Every tutorial tells you to set up distributed workers and message brokers. "
            f"For most projects, that is just extra moving parts that fail silently at 3 AM.\n\n"
            f"[0:24 - 0:38] BODY BLOCK 2\n"
            f"Visual Direction: Terminal benchmark test running in real-time with sub-50ms latencies.\n"
            f"Audio (Spoken): We replaced the entire stack with an in-memory worker loop. "
            f"It uses 38MB of RAM and handles thousands of jobs without breaking a sweat.\n\n"
            f"[0:38 - 0:45] OUTRO & CTA\n"
            f"Visual Direction: Host points to caption link.\n"
            f"Audio (Spoken): Save this reel and check the caption for the benchmark code.\n\n"
            f"---\n"
            f"**Caption**:\n\n"
            f"Complexity is technical debt you pay interest on every sprint.\n\n"
            f"Here is why we deleted our worker containers and moved to a streamlined async runtime for {topic}.\n\n"
            f"Full code walkthrough available in bio.\n\n"
            f"#DevLife #CodingAesthetic #SystemArchitecture #SoftwareEngineer #MinimalTech"
        )


# Exported platform agent and factory aliases
PlatformAgent = InstagramPlatformAgent


def get_agent() -> InstagramPlatformAgent:
    """Factory function for InstagramPlatformAgent."""
    return InstagramPlatformAgent()
