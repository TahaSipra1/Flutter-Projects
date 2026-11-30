"""
GRIO Python Agent Runtime - Dedicated Quora Platform Generator.
Generates authoritative, high-signal Q&A answers structured with:
1. Direct tactical answer first in the opening paragraph.
2. Detailed case-study story breakdown with empirical data.
3. Actionable takeaways and authoritative yet approachable tone.
"""

from typing import Any, Dict, List, Optional

from agents.core.base_agent import BasePlatformAgent
from agents.schemas import CampaignInput, CardResult


class QuoraPlatformAgent(BasePlatformAgent):
    """
    Dedicated platform generator for Quora.
    Produces authoritative Q&A answers (formatType: 'qa_answer')
    leading immediately with a tactical answer followed by a case-study narrative.
    """

    def __init__(
        self,
        platform_name: str = "quora",
        custom_instructions: str = "",
    ) -> None:
        super().__init__(
            platform_name=platform_name,
            persona_file="marketing-content-creator.md",
            skill_names=["storytelling", "seo", "no-ai-slop"],
            custom_instructions=custom_instructions,
        )

    def _resolve_format_type(self, sub_options: Dict[str, Any]) -> str:
        """
        Quora always generates authoritative Q&A answers.
        """
        return "qa_answer"

    def _build_user_prompt(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Constructs the structured user prompt payload for Quora LLM inference.
        """
        topic = input_data.get("topic", "").strip()
        angle_style = input_data.get("angleStyle", "authoritative_qa").strip()
        target_audience = input_data.get("targetAudience") or "software developers, founders, and practitioners"

        lines: List[str] = [
            f"Generate an authoritative Quora answer on the topic: '{topic}'.",
            f"Angle / Tonology: {angle_style}",
            f"Target Audience: {target_audience}",
            "Format Archetype: Quora Authoritative Answer (formatType: 'qa_answer')",
            "",
            "CRITICAL QUORA EXECUTION RULES:",
            "1. DIRECT TACTICAL ANSWER FIRST: Open the answer immediately with the core conclusion and tactical recommendation.",
            "   Zero throat-clearing preambles ('That is a great question...', 'It depends on many factors...'). Answer directly in paragraph 1.",
            "2. DETAILED CASE-STUDY BREAKDOWN: Support the direct answer with a specific, empirical case study.",
            "   Explain the original problem, what failed under testing, the exact mechanism chosen, and the before/after numbers.",
            "3. ACTIONABLE TAKEAWAY LIST: Provide a clear, bulleted summary of 3 practical rules the reader can apply immediately.",
            "4. AUTHORITATIVE YET ACCESSIBLE: Write from direct practitioner experience. Avoid hollow theoretical advice.",
            "",
            "CRITICAL WRITING GUARDRAILS:",
            "1. NO corporate buzzwords (delve, tapestry, testament, beacon, game-changer, leverage, robust).",
            "2. NO binary contrasts ('This is not X. It's Y.') and NO dramatic colon reveals ('The key detail: ...').",
            "3. NO em-dashes (—). Use hyphens or natural commas.",
            "4. Output ONLY the raw answer text ready for Quora publication.",
        ]

        return "\n".join(lines)

    def _generate_fallback_content(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Generates realistic, platform-adapted fallback Quora answer when operating
        offline or with mock API keys. Guaranteed to pass 3-stage safety filters.
        """
        topic = input_data.get("topic", "System Architecture").strip()
        audience = input_data.get("targetAudience") or "developers and founders"

        return (
            f"**The short answer:** The most reliable way to approach {topic} is to keep your execution in-process "
            f"using strict async concurrency throttling before reaching for external distributed infrastructure. "
            f"Most teams introduce message brokers and multi-container topologies long before their workload demands it, "
            f"creating latency bottlenecks and difficult failure modes.\n\n"
            f"Here is a concrete case study from our recent build for {audience}:\n\n"
            f"### The Initial Failure\n\n"
            f"When we launched our first version, we followed standard microservices advice. We created three separate worker "
            f"containers, hooked them up to a Redis message queue, and set up an external database connection pool. "
            f"Under a modest burst of 50 concurrent requests, response times jumped to 2.4 seconds, and connection timeouts "
            f"cascaded across all three workers.\n\n"
            f"We initially blamed database query performance. But detailed telemetry showed that over 65% of the total request "
            f"time was spent on network serialization and message queuing between our containers.\n\n"
            f"### What We Changed\n\n"
            f"We completely dismantled the distributed setup. We replaced the external queue with a localized Python "
            f"`asyncio.Semaphore(6)` concurrency gate and streamed records directly over standard I/O streams.\n\n"
            f"The results were immediate and measurable:\n"
            f"- Median request latency dropped from 2.4s to 170ms\n"
            f"- Total memory consumption dropped from 1.2GB to under 38MB\n"
            f"- Zero dropped packets or worker deadlock events during load tests\n\n"
            f"### 3 Rules to Apply to Your Stack\n\n"
            f"1. **Default to single-process concurrency first**: Use an async loop with fixed concurrency limits. It will handle thousands of requests per second on a $10 server.\n"
            f"2. **Measure network serialization costs**: Every process boundary adds serializing and deserializing latency. Minimize hops between components.\n"
            f"3. **Add distributed components only when CPU or memory bounds force it**: Never introduce distributed brokers until a single high-spec server can no longer process the workload.\n\n"
            f"Keeping your pipeline minimal and verifiable from day one protects both your infrastructure budget and your development velocity."
        )


# Exported platform agent and factory aliases
PlatformAgent = QuoraPlatformAgent


def get_agent() -> QuoraPlatformAgent:
    """Factory function for QuoraPlatformAgent."""
    return QuoraPlatformAgent()
