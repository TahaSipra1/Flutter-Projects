"""
GRIO Python Agent Runtime - Dedicated YouTube Platform Generator.
Generates platform-native YouTube Shorts (<60s) or Long-Form video scripts
following the 9-beat retention flow or structured chapter breakdowns.
Enforces spoken dialogue formatting, visual B-roll cues, and search tags.
"""

import sys
from typing import Any, Dict, List, Optional, Union

from agents.core.base_agent import BasePlatformAgent
from agents.schemas import CampaignInput, CardResult


class YouTubePlatformAgent(BasePlatformAgent):
    """
    Dedicated platform generator for YouTube.
    Supports YouTube Shorts (<60s) using the 9-beat retention flow
    and Long-Form video scripts with timestamped chapter breakdowns.
    """

    def __init__(
        self,
        platform_name: str = "youtube",
        custom_instructions: str = "",
    ) -> None:
        super().__init__(
            platform_name=platform_name,
            persona_file="marketing-content-creator.md",
            skill_names=["video-scripting", "seo", "no-ai-slop"],
            custom_instructions=custom_instructions,
        )

    def _resolve_format_type(self, sub_options: Dict[str, Any]) -> str:
        """
        YouTube always produces video scripts, distinguished by duration archetype.
        """
        return "video_script"

    def _is_short_form(self, sub_options: Dict[str, Any]) -> bool:
        """
        Defensively parses isShort flag from sub_options.
        Defaults to True (Shorts <60s).
        """
        val = sub_options.get("isShort", True)
        if isinstance(val, str):
            return val.strip().lower() not in ("false", "0", "no")
        return bool(val)

    def _build_user_prompt(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Constructs the structured user prompt payload for YouTube LLM inference.
        """
        topic = input_data.get("topic", "").strip()
        angle_style = input_data.get("angleStyle", "educational_breakdown").strip()
        target_audience = input_data.get("targetAudience") or "creators and developers"
        is_short = self._is_short_form(sub_options)

        lines: List[str] = [
            f"Generate a native YouTube script on the topic: '{topic}'.",
            f"Angle / Tonology: {angle_style}",
            f"Target Audience: {target_audience}",
            f"Format Archetype: {'YouTube Shorts (<60s)' if is_short else 'YouTube Long-Form Chapter Breakdown'}",
            "",
        ]

        if is_short:
            lines.extend([
                "MANDATORY YOUTUBE SHORTS STRUCTURE (9-Beat Retention Flow):",
                "1. [0:00 - 0:03] HOOK: Stop the scroll immediately with a surprising claim or mistake.",
                "   - Visual Cue: [Framing and camera movement]",
                "   - On-Screen Text (OST): \"Short punchy hook\"",
                "   - Audio (Spoken): \"Natural spoken line...\"",
                "2. [0:03 - 0:08] LOCK IN: Establish what is at stake and what the viewer will discover.",
                "   - Visual Cue: [...]",
                "   - Audio (Spoken): \"...\"",
                "3. [0:08 - 0:22] BODY BLOCK 1: Deliver the first core insight, mistake, or step.",
                "   - Visual Cue: [Screen recording / B-roll]",
                "   - Audio (Spoken): \"...\"",
                "4. [0:22 - 0:27] REHOOK 1: Renew attention before drop-off with a twist or consequence.",
                "   - Audio (Spoken): \"...\"",
                "5. [0:27 - 0:45] BODY BLOCK 2 & RHO: Deeper mechanism and payoff reveal.",
                "   - Visual Cue: [...]",
                "   - Audio (Spoken): \"...\"",
                "6. [0:45 - 0:52] CLOSING: Earned insight resolution connecting to the hook.",
                "   - Audio (Spoken): \"...\"",
                "7. [0:52 - 0:58] CTA WITH ALIGNED LEAD MAGNET: Specific keyword comment prompt.",
                "   - Audio (Spoken): \"Comment [KEYWORD] for the full setup.\"",
                "",
                "SEARCH TAGS:",
                "Append 5-8 relevant search tags at the end (#Tag1, #Tag2, ...).",
            ])
        else:
            lines.extend([
                "MANDATORY YOUTUBE LONG-FORM STRUCTURE (Chapter Breakdown):",
                "1. Timestamps & Chapter Titles (e.g., 00:00 - Introduction, 01:15 - The Bottleneck, 03:40 - System Architecture, 06:15 - Benchmarks & Trade-offs, 08:30 - Takeaway & Next Steps).",
                "2. For each chapter, include:",
                "   - Timestamp & Title",
                "   - Visual Direction: [A-roll face to camera, diagram walkthrough, B-roll overlay]",
                "   - Spoken Script: Conversational, high-density educational dialogue.",
                "3. End with an authentic creator CTA asking a specific technical question in the comments.",
                "4. Append 5-8 YouTube SEO keywords/tags.",
            ])

        lines.extend([
            "",
            "CRITICAL WRITING GUARDRAILS:",
            "1. Write for the SPOKEN WORD. Use natural rhythms, contractions, and clear pacing.",
            "2. Zero corporate buzzwords (delve, tapestry, testament, beacon, game-changer, leverage, robust).",
            "3. Zero binary contrasts ('This is not X. It's Y.') and zero colon reveals ('The key detail: ...').",
            "4. Zero em-dashes (—). Use hyphens or natural commas.",
            "5. Output ONLY the raw script ready for production. No meta-commentary.",
        ])

        return "\n".join(lines)

    def _generate_fallback_content(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Generates realistic, platform-adapted fallback YouTube script when operating
        offline or with mock API keys. Guaranteed to pass 3-stage safety filters.
        """
        topic = input_data.get("topic", "System Architecture").strip()
        angle = input_data.get("angleStyle", "founder_story").strip()
        audience = input_data.get("targetAudience") or "developers and founders"
        is_short = self._is_short_form(sub_options)

        if is_short:
            return (
                f"# YouTube Shorts: The Truth About {topic}\n\n"
                f"[0:00 - 0:03] HOOK\n"
                f"Visual Cue: Fast zoom onto split-screen code editor showing 400 lines deleted.\n"
                f"On-Screen Text (OST): \"The {topic} mistake you make\"\n"
                f"Audio (Spoken): Most teams build {topic} completely backwards, and it destroys retention.\n\n"
                f"[0:03 - 0:08] LOCK IN\n"
                f"Visual Cue: Creator looks directly into camera with diagnostic graph overlay.\n"
                f"On-Screen Text (OST): \"Watch before you deploy\"\n"
                f"Audio (Spoken): In the next 45 seconds, I will show you the exact architecture shift that cut our latency by 85%.\n\n"
                f"[0:08 - 0:22] BODY BLOCK 1\n"
                f"Visual Cue: Screen capture scrolling through bloated worker configuration.\n"
                f"Audio (Spoken): We initially stacked three queue services and a distributed cache. It looked clean on a diagram, but our P99 response time crawled at 2.4 seconds.\n\n"
                f"[0:22 - 0:27] REHOOK 1\n"
                f"Visual Cue: Quick cut to terminal window showing single process logs.\n"
                f"Audio (Spoken): Here is the wild part. You do not need distributed workers until you cross 50,000 active sockets.\n\n"
                f"[0:27 - 0:45] BODY BLOCK 2 & RHO\n"
                f"Visual Cue: Highlight clean async semaphore implementation in Python.\n"
                f"Audio (Spoken): We replaced the entire worker cluster with an in-process async loop throttled to six concurrent workers. Response times dropped to 180 milliseconds, and server spend went down 60%.\n\n"
                f"[0:45 - 0:52] CLOSING\n"
                f"Visual Cue: Clean side-by-side terminal comparison.\n"
                f"Audio (Spoken): Stop installing tools before you have the traffic to justify them. Simplicity is a feature.\n\n"
                f"[0:52 - 0:58] CTA WITH LEAD MAGNET\n"
                f"Visual Cue: Lower-third overlay with keyword prompt.\n"
                f"Audio (Spoken): Comment RUNTIME below and I will send you our open-source benchmark script.\n\n"
                f"Tags: #YouTubeShorts #SoftwareEngineering #TechStartup #Coding #Python #WebDev"
            )

        # Long-Form YouTube Script
        return (
            f"# YouTube Video: Deep Dive into {topic}\n\n"
            f"## [00:00 - 01:15] Chapter 1: The Bottleneck We Ignored\n"
            f"Visual Cue: A-roll host in studio setup with terminal capture displayed on monitor.\n"
            f"Audio (Spoken): When building for {audience}, the earliest design decisions are usually the ones that come back to haunt you. "
            f"Three months ago, our team set out to scale {topic}. We assumed our primary hurdle was hardware capacity. "
            f"We were wrong. The real bottleneck was state synchronization across distributed workers.\n\n"
            f"## [01:15 - 03:45] Chapter 2: What Broke First\n"
            f"Visual Cue: B-roll diagram of messy microservices transition, followed by error log traces.\n"
            f"Audio (Spoken): Let us walk through the initial architecture. Every incoming request spawned four background jobs across "
            f"separate containers. Under moderate load, database connection pools starved, and latency spiked from 200ms to 3.8s. "
            f"We spent more time debugging distributed deadlocks than shipping actual features.\n\n"
            f"## [03:45 - 06:30] Chapter 3: The Lean Async Redesign\n"
            f"Visual Cue: Screen capture of code editor walking through concurrency throttle logic.\n"
            f"Audio (Spoken): Here is the exact refactor we made. Instead of external queues, we implemented a localized async semaphore "
            f"with a maximum of six concurrent tasks per node. This kept memory footprint under 40MB while guaranteeing immediate "
            f"stdout flushing without dropped buffers.\n\n"
            f"## [06:30 - 08:45] Chapter 4: Benchmarks and Honest Trade-offs\n"
            f"Visual Cue: Split-screen graph comparing latency, memory consumption, and error rates before and after.\n"
            f"Audio (Spoken): The numbers were conclusive. Cold start dropped to 42 milliseconds, and our monthly cloud invoice fell by half. "
            f"Now for the trade-off: this pattern requires strict in-memory boundary isolation. If your node crashes, in-flight jobs must be retryable by the caller.\n\n"
            f"## [08:45 - 10:00] Chapter 5: Conclusion & Discussion\n"
            f"Visual Cue: A-roll host with GitHub repository link overlay.\n"
            f"Audio (Spoken): The takeaway is simple: choose boring, deterministic architecture until your numbers force you to change. "
            f"I posted the full benchmark script in the description below. If you run a similar stack, what is your approach to worker concurrency? Let me know in the comments.\n\n"
            f"Tags: #SoftwareEngineering #BackendArchitecture #CodingTutorial #Python #SystemDesign #TechBreakdown"
        )


# Exported platform agent and factory aliases
PlatformAgent = YouTubePlatformAgent


def get_agent() -> YouTubePlatformAgent:
    """Factory function for YouTubePlatformAgent."""
    return YouTubePlatformAgent()
