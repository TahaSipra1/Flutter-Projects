"""
GRIO Python Agent Runtime - Dedicated Product Hunt Platform Generator.
Generates launch directory copy adhering strictly to Product Hunt conventions:
1. Punchy tagline (< 60 characters)
2. Problem-solution elevator pitch with key features
3. Authentic Maker first comment with founder story and community Q&A ask
"""

from typing import Any, Dict, List, Optional

from agents.core.base_agent import BasePlatformAgent
from agents.schemas import CampaignInput, CardResult


class ProductHuntPlatformAgent(BasePlatformAgent):
    """
    Dedicated platform generator for Product Hunt.
    Produces conversion-focused launch copy (formatType: 'launch_directory')
    featuring taglines under 60 chars, structured problem-solution pitches, and Maker comments.
    """

    def __init__(
        self,
        platform_name: str = "product_hunt",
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
        Product Hunt always generates launch directory copy.
        """
        return "launch_directory"

    def _build_user_prompt(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Constructs the structured user prompt payload for Product Hunt LLM inference.
        """
        topic = input_data.get("topic", "").strip()
        angle_style = input_data.get("angleStyle", "product_launch").strip()
        target_audience = input_data.get("targetAudience") or "founders, developers, and product builders"

        lines: List[str] = [
            f"Generate Product Hunt launch directory copy for the product/topic: '{topic}'.",
            f"Angle / Tonology: {angle_style}",
            f"Target Audience: {target_audience}",
            "Format Archetype: Product Hunt Launch Copy (formatType: 'launch_directory')",
            "",
            "CRITICAL PRODUCT HUNT EXECUTION RULES:",
            "1. TAGLINE CONSTRAINTS: Exactly one punchy tagline that is STRICTLY UNDER 60 CHARACTERS. No exceptions.",
            "2. PROBLEM & SOLUTION ELEVATOR PITCH:",
            "   - The Problem: What painful, repetitive bottleneck does the audience suffer from today?",
            "   - The Solution: How does this tool solve it directly with verifiable mechanisms?",
            "   - Key Features: 3 to 4 concise bullet points highlighting unique capabilities.",
            "3. MAKER FIRST COMMENT:",
            "   - Write a candid, first-person founder comment ('Hey Product Hunt community!').",
            "   - Share the authentic backstory of why you built this tool and what failed in existing alternatives.",
            "   - Explicitly ask the community for feedback, questions, and feature suggestions.",
            "",
            "CRITICAL WRITING GUARDRAILS:",
            "1. NO corporate buzzwords (delve, tapestry, testament, beacon, game-changer, revolutionary, cutting-edge, leverage, robust).",
            "2. NO binary contrasts ('This is not X. It's Y.') and NO dramatic colon reveals ('The key detail: ...').",
            "3. NO em-dashes (—). Use hyphens or natural commas.",
            "4. Output ONLY the raw structured launch copy.",
        ]

        return "\n".join(lines)

    def _generate_fallback_content(
        self,
        input_data: Dict[str, Any],
        sub_options: Dict[str, Any],
    ) -> str:
        """
        Generates realistic, platform-adapted fallback Product Hunt launch copy when operating
        offline or with mock API keys. Guaranteed to pass < 60-char tagline limit and 3-stage safety filters.
        """
        topic = input_data.get("topic", "GRIO Content Engine").strip()
        audience = input_data.get("targetAudience") or "founders and engineers"

        return (
            f"**Tagline**: Platform-native anti-slop content for 14 networks\n\n"
            f"### The Problem\n\n"
            f"Every founder knows that publishing content across multiple social platforms is critical for distribution. "
            f"However, existing AI tools produce generic marketing fluff filled with buzzwords, robotic cadences, "
            f"and identical formatting that triggers immediate downvotes in technical communities.\n\n"
            f"### The Solution: {topic}\n\n"
            f"We built a multi-agent engine specifically designed for {audience}. Instead of generic generation, "
            f"it enforces strict platform-native constraints across 14 networks simultaneously, automatically filtering out "
            f"corporate jargon before you publish.\n\n"
            f"### Key Highlights\n\n"
            f"- **14 Platform-Native Pipelines**: Tailored formatting for Reddit, Hacker News, X, LinkedIn, Threads, and more.\n"
            f"- **3-Stage Anti-Slop Filter**: Procedural lexical cleaning and policy enforcement on every draft.\n"
            f"- **Sub-Second Streaming**: Asynchronous stdio pipelines delivering cards in real time.\n"
            f"- **Zero Hallucinated Numbers**: Emphasizes concrete benchmarks, code snippets, and verifiable metrics.\n\n"
            f"---\n\n"
            f"### Maker First Comment\n\n"
            f"Hey Product Hunt! 👋\n\n"
            f"I am one of the makers behind {topic}. We spent months watching founders struggle to maintain "
            f"an authentic online presence without spending four hours every day reformatting the same update across ten tabs. "
            f"Most automated tools made things worse by flooding feeds with obvious corporate boilerplate.\n\n"
            f"We wanted an engine that felt like an experienced technical copywriter sitting next to you: someone who knows "
            f"never to drop outbound links in Reddit posts, how to format canonical THBM insights for LinkedIn, and how to "
            f"keep tweets punchy and concise.\n\n"
            f"Everything runs through our local async runtime with live safety auditing. We would love your honest feedback: "
            f"What is the most tedious part of your cross-platform workflow today, and what networks would you like to see next?"
        )


# Exported platform agent and factory aliases
PlatformAgent = ProductHuntPlatformAgent


def get_agent() -> ProductHuntPlatformAgent:
    """Factory function for ProductHuntPlatformAgent."""
    return ProductHuntPlatformAgent()
