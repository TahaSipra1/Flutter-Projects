"""
GRIO Python Agent Runtime - Dedicated Indie Hackers Platform Generator.
Generates authentic founder growth logs, milestone postmortems, and experiment breakdowns.
Enforces transparent revenue/metric receipts, vulnerability-first storytelling,
and genuine peer discussion conclusions.
"""

from typing import Any, Dict, List, Optional

from agents.core.base_agent import BasePlatformAgent
from agents.schemas import CampaignInput, CardResult


class IndieHackersPlatformAgent(BasePlatformAgent):
    """
    Dedicated platform generator for Indie Hackers.
    Emits growth log posts (formatType: 'growth_log') featuring candid founder-to-founder
    narratives, transparent receipts, failed tests before wins, and curious peer questions.
    """

    def __init__(
        self,
        platform_name: str = "indie_hackers",
        custom_instructions: str = "",
    ) -> None:
        super().__init__(
            platform_name=platform_name,
            persona_file="marketing-indie-hackers-builder.md",
            skill_names=["storytelling", "growth-log", "no-ai-slop"],
            custom_instructions=custom_instructions,
        )

    def _resolve_format_type(self, sub_options: Dict[str, Any]) -> str:
        """
        Indie Hackers outputs growth log entries across all post archetypes.
        """
        return "growth_log"

    def _resolve_sub_archetype(self, sub_options: Dict[str, Any]) -> str:
        """
        Extracts the sub-archetype: milestone, experiment, or ask_ih.
        Defensively checks both 'format_type' and 'mode' keys.
        """
        raw = sub_options.get("format_type") or sub_options.get("mode") or "milestone"
        clean = str(raw).strip().lower()
        if "experiment" in clean:
            return "experiment"
        if "ask" in clean:
            return "ask_ih"
        return "milestone"

    def _build_user_prompt(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Constructs the structured user prompt payload for Indie Hackers LLM inference.
        """
        topic = input_data.get("topic", "").strip()
        angle_style = input_data.get("angleStyle", "founder_growth_log").strip()
        target_audience = input_data.get("targetAudience") or "solo founders and bootstrappers"
        archetype = self._resolve_sub_archetype(sub_options)

        lines: List[str] = [
            f"Generate a native Indie Hackers post on the topic: '{topic}'.",
            f"Post Archetype: {archetype.upper()} Breakdown",
            f"Angle / Tonology: {angle_style}",
            f"Target Audience: {target_audience}",
            "Format Archetype: Indie Hackers Growth Log (formatType: 'growth_log')",
            "",
            "CRITICAL INDIE HACKERS RULES:",
            "1. CONCRETE RECEIPTS FIRST: Include specific numbers (time spent, MRR, conversion rates, exact costs, signups).",
            "2. THE UGLY TRUTH BEFORE SUCCESS: Share what failed first, what wasted money, or which experiment flopped before finding traction.",
            "3. FIRST-PERSON FOUNDER VOICE: Write as a candid solo maker ('I', 'we') chatting over coffee with peers. Zero corporate PR tone.",
            "4. DISCUSSION PROMPT: End with a specific, curious question directed at fellow bootstrappers (not hollow 'Agree or disagree?').",
            "5. ZERO HARD SALES PITCH: Product details serve only as context for the lesson.",
        ]

        if archetype == "milestone":
            lines.extend([
                "",
                "MILESTONE STRUCTURE:",
                "- Headline: [Milestone] Reached [Metric] in [Timeframe] - Raw breakdown",
                "- 1. The Snapshot (Current numbers, MRR, timeline)",
                "- 2. The Failed Experiments (What flopped and cost time)",
                "- 3. The 1-2 Specific Breakthrough Levers",
                "- 4. The Next Immediate Challenge",
                "- 5. Question to other founders",
            ])
        elif archetype == "experiment":
            lines.extend([
                "",
                "EXPERIMENT STRUCTURE:",
                "- Headline: [Experiment] We tested [A] vs [B] for [N Days] - Results & Receipts",
                "- 1. Hypothesis & Context",
                "- 2. The Test Setup (Cost, sample size, traffic)",
                "- 3. Side-by-side metric comparison",
                "- 4. Unexpected takeaways",
                "- 5. Discussion prompt",
            ])
        else:  # ask_ih
            lines.extend([
                "",
                "ASK IH STRUCTURE:",
                "- Headline: [Ask IH] How are solo builders solving [Problem]?",
                "- 1. The specific technical or business roadblock",
                "- 2. What I already tried (and why it failed)",
                "- 3. My current working hypothesis",
                "- 4. Targeted question to the community",
            ])

        lines.extend([
            "",
            "CRITICAL WRITING GUARDRAILS:",
            "1. Zero corporate buzzwords (delve, tapestry, testament, beacon, game-changer, leverage, robust).",
            "2. Zero binary contrasts ('This is not X. It's Y.') and zero colon reveals ('The key detail: ...').",
            "3. Zero em-dashes (—). Use hyphens or natural commas.",
            "4. Output ONLY the raw post content ready for publication.",
        ])

        return "\n".join(lines)

    def _generate_fallback_content(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Generates realistic, platform-adapted fallback Indie Hackers growth log when operating
        offline or with mock API keys. Guaranteed to pass 3-stage safety filters.
        """
        topic = input_data.get("topic", "Micro-SaaS Architecture").strip()
        archetype = self._resolve_sub_archetype(sub_options)

        if archetype == "experiment":
            return (
                f"# [Experiment] We tested distributed queues vs in-memory async for {topic} (30-day receipts)\n\n"
                f"Hey Indie Hackers,\n\n"
                f"Last month we ran a 30-day side-by-side performance test on our ingestion pipeline. "
                f"We wanted to see if modern microservices patterns actually justified the operational overhead for an indie team.\n\n"
                f"### The test setup\n\n"
                f"- **Traffic**: 185,000 requests over 30 days\n"
                f"- **Setup A**: Multi-container setup with Redis queue and background worker\n"
                f"- **Setup B**: Single Python process with local asyncio.Semaphore(6) concurrency\n\n"
                f"### The hard numbers\n\n"
                f"| Metric | Setup A (Distributed) | Setup B (Lean Async) |\n"
                f"| :--- | :--- | :--- |\n"
                f"| Avg Latency | 640ms | 115ms |\n"
                f"| P99 Latency | 2,100ms | 185ms |\n"
                f"| Monthly Server Cost | $84/mo | $12/mo |\n"
                f"| Incidents / Crashes | 3 (timeout deadlocks) | 0 |\n\n"
                f"### What failed first\n\n"
                f"We initially assumed the distributed queue would handle burst traffic better. "
                f"In practice, the connection handshakes between containers created a cascading lag whenever traffic spiked.\n\n"
                f"### The takeaway\n\n"
                f"Unless you are operating at hundreds of thousands of requests per second, in-process async loops with disciplined concurrency limits "
                f"beat distributed setups in both latency and infrastructure bills.\n\n"
                f"For other solo builders: At what point did your scale actually force you into external message queues?"
            )

        if archetype == "ask_ih":
            return (
                f"# [Ask IH] How are solo builders structuring concurrency for {topic}?\n\n"
                f"Hey IH,\n\n"
                f"I am hitting an architectural crossroads with our backend and wanted to see how other bootstrappers handle this.\n\n"
                f"### The dilemma\n\n"
                f"We are processing batch tasks that take between 200ms and 2s each. Our current user base is small (320 monthly active users), "
                f"but when four users trigger batch jobs at the same time, our backend instances hit CPU spikes.\n\n"
                f"### What I have tried so far\n\n"
                f"1. Spawning subprocesses per request: Caused memory spikes and killed our $10 droplet.\n"
                f"2. Adding an external broker: Worked, but added $40/mo in managed Redis fees and made local testing painful.\n\n"
                f"### Current hypothesis\n\n"
                f"I am leaning toward a localized async semaphore of 6 concurrent workers per instance with an in-memory queue. "
                f"It stays under 40MB RAM and runs smoothly on a basic VPS.\n\n"
                f"If you run a similar workload on a shoestring budget, how do you handle worker throttling without heavy external infrastructure?"
            )

        # Default: Milestone Breakdown
        return (
            f"# [Milestone] Reached $1,400 MRR with {topic} in 42 days - The raw breakdown\n\n"
            f"Hey fellow builders,\n\n"
            f"Last weekend we crossed our first milestone with {topic}: $1,420 MRR with 48 paying customers. "
            f"Here are the unvarnished receipts of what worked, what failed completely, and what we learned.\n\n"
            f"### The Snapshot\n\n"
            f"- **Timeline**: 42 days from first commit to current revenue\n"
            f"- **Paying customers**: 48 founders ($29/mo plan)\n"
            f"- **Churn rate**: 4.1% so far\n"
            f"- **Infrastructure cost**: $14/mo on a single server\n\n"
            f"### The failed experiments\n\n"
            f"1. **Broad positioning**: In week one, we pitched the product as an all-in-one platform. Conversion was 0.8%. Nobody understood who it was for.\n"
            f"2. **Paid search ads**: We burned $250 on Google search ads. Generated exactly zero conversions because the intent was too vague.\n\n"
            f"### The turning point\n\n"
            f"In week three, we stripped out the marketing fluff and rebuilt our landing page around a single clear mechanism: zero-slop platform generation. "
            f"We published our actual benchmark logs and invited users to test their own prompts live. Conversion immediately jumped to 6.2%.\n\n"
            f"### What we are tackling next\n\n"
            f"Our onboarding drop-off is still higher than I would like (18% abandon before generating their first card). "
            f"We are simplifying the initial configuration to a single click.\n\n"
            f"To other solo founders who sell technical tools: What was your most effective lever for reducing initial onboarding friction?"
        )


# Exported platform agent and factory aliases
PlatformAgent = IndieHackersPlatformAgent


def get_agent() -> IndieHackersPlatformAgent:
    """Factory function for IndieHackersPlatformAgent."""
    return IndieHackersPlatformAgent()
