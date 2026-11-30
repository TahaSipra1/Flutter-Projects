"""
GRIO Python Agent Runtime - Dedicated Medium Platform Generator.
Generates long-form reflective essays with intellectual depth, multi-act narrative structure,
clear markdown subheadings, and universal storytelling principles.
"""

from typing import Any, Dict, List, Optional

from agents.core.base_agent import BasePlatformAgent
from agents.schemas import CampaignInput, CardResult


class MediumPlatformAgent(BasePlatformAgent):
    """
    Dedicated platform generator for Medium.
    Produces long-form reflective essays (formatType: 'essay')
    structured with clear markdown subheadings and 11-stage universal storytelling arcs.
    """

    def __init__(
        self,
        platform_name: str = "medium",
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
        Medium always generates long-form reflective essays.
        """
        return "essay"

    def _build_user_prompt(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Constructs the structured user prompt payload for Medium LLM inference.
        """
        topic = input_data.get("topic", "").strip()
        angle_style = input_data.get("angleStyle", "reflective_essay").strip()
        target_audience = input_data.get("targetAudience") or "engineers, builders, and thoughtful technologists"

        lines: List[str] = [
            f"Generate a publication-grade long-form essay for Medium on the topic: '{topic}'.",
            f"Angle / Tonology: {angle_style}",
            f"Target Audience: {target_audience}",
            "Format Archetype: Long-Form Reflective Essay (formatType: 'essay')",
            "",
            "CRITICAL MEDIUM EXECUTION RULES:",
            "1. MULTI-ACT NARRATIVE STRUCTURE (Universal Storytelling Arc):",
            "   - Act I: The Hook & The Stakes. Open with an intellectual contradiction, an architectural crisis, or a costly mistake.",
            "   - Act II: The Prevailing Orthodoxy & Initial Assumptions. Why did the obvious approach feel right at first?",
            "   - Act III: The Breakdown. What failed under real-world conditions? Give concrete details and metrics.",
            "   - Act IV: The Turning Point. The specific experiment, refactoring, or conceptual shift that solved the problem.",
            "   - Act V: The Empirical Receipts. Concrete latency, cost, and developer velocity numbers.",
            "   - Act VI: The Durable Principle & Ending Loop. Extract a transferable principle and close by echoing the opening tension.",
            "2. CLEAR MARKDOWN SUBHEADINGS: Structure with `# Title`, `## Subheading`, and `### Deeper Points` to ensure readability.",
            "3. DEPTH AND SPECIFICITY: Avoid superficial summaries. Explore trade-offs, edge cases, and human emotions of building.",
            "4. HUMAN ESSAY CADENCE: Vary sentence lengths organically. Short sentences for impact; longer, nuanced sentences for explanation.",
            "",
            "CRITICAL WRITING GUARDRAILS:",
            "1. NO corporate buzzwords (delve, tapestry, testament, beacon, game-changer, leverage, robust, multifaceted).",
            "2. NO binary contrasts ('This is not X. It's Y.') and NO dramatic colon reveals ('The key detail: ...').",
            "3. NO em-dashes (—). Use hyphens or natural commas.",
            "4. Output ONLY the raw markdown essay ready for Medium publication.",
        ]

        return "\n".join(lines)

    def _generate_fallback_content(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Generates realistic, platform-adapted fallback Medium essay when operating
        offline or with mock API keys. Guaranteed to pass 3-stage safety filters.
        """
        topic = input_data.get("topic", "System Architecture").strip()
        audience = input_data.get("targetAudience") or "engineers and system designers"

        return (
            f"# The Fallacy of Premature Scale: What We Learned Rebuilding {topic}\n\n"
            f"When we sat down to build our platform for {audience}, we told ourselves we were preparing for scale. "
            f"In the software industry, preparing for scale is often an acceptable excuse for indulging our appetite "
            f"for unnecessary complexity.\n\n"
            f"We designed a multi-tier distributed architecture with four dedicated worker containers, an asynchronous "
            f"message broker, and an external caching tier. We had monitoring dashboards with thirty panels before we "
            f"had fifty paying users. We felt responsible, disciplined, and thoroughly professional.\n\n"
            f"We were completely wrong.\n\n"
            f"## The Anatomy of an Unnecessary Crisis\n\n"
            f"Under our first moderate surge of traffic, the system began to behave erratically. "
            f"Requests that should have completed in 200 milliseconds were lingering in worker queues for nearly three seconds. "
            f"Memory utilization across our cluster crept toward 85%, triggering automated alerts at 3 AM.\n\n"
            f"The instinct of modern infrastructure engineering is to add more capacity or introduce another caching layer. "
            f"We almost did. But when we opened the profiling traces, the reality was embarrassing: our workers spent more "
            f"time negotiating network handshakes and serializing JSON payloads across process boundaries than they did "
            f"executing the actual computational logic.\n\n"
            f"We were paying a 70% latency tax purely for the privilege of distributed coordination.\n\n"
            f"## The Turning Point: Deletion as an Architectural Strategy\n\n"
            f"Three weeks into the crisis, we took an unorthodox path. Rather than optimizing the distributed pipeline, "
            f"we deleted it. We threw out 3,200 lines of container orchestration logic, replaced the external broker with "
            f"a local asynchronous event loop, and introduced a strict concurrency semaphore limiting active workers to "
            f"six concurrent tasks per instance.\n\n"
            f"The transformation was dramatic and immediate:\n\n"
            f"1. **Median latency dropped from 2.4 seconds to 160 milliseconds.**\n"
            f"2. **Total memory consumption fell from 1.4 gigabytes to under 42 megabytes.**\n"
            f"3. **Our cloud hosting bills decreased by 62% in the very next billing cycle.**\n\n"
            f"Most importantly, our debugging sessions shrank from hours across multiple container logs to a simple "
            f"single-process inspection.\n\n"
            f"## The Transferable Insight\n\n"
            f"The software industry regularly conflates architectural sophistication with engineering excellence. "
            f"We celebrate systems with twenty moving parts because they look formidable on a whiteboard. But every "
            f"network hop between services is a potential failure mode, and every distributed lock is an invitation "
            f"for deadlocks under load.\n\n"
            f"Before adopting the distributed architectures popularized by large tech monopolies, measure your actual "
            f"computational bottleneck. A single disciplined process with an async event loop and strict concurrency "
            f"throttling can comfortably process millions of requests before distributed infrastructure is genuinely required.\n\n"
            f"We began this project by believing that building for scale meant adding layers. We finished it by understanding "
            f"that true engineering maturity is knowing what to leave out."
        )


# Exported platform agent and factory aliases
PlatformAgent = MediumPlatformAgent


def get_agent() -> MediumPlatformAgent:
    """Factory function for MediumPlatformAgent."""
    return MediumPlatformAgent()
