"""
GRIO Python Agent Runtime Pydantic v2 Schemas.
Defines typed validation models for campaign input, card output, error contracts,
and real-time card refinements, matching the TypeScript bridge and Prisma database models.
"""

from typing import Any, Dict, List, Optional
from pydantic import BaseModel, ConfigDict, Field, model_validator


class GRIOBaseModel(BaseModel):
    """Base model enforcing clean validation and JSON serialization defaults."""

    model_config = ConfigDict(
        extra="ignore",
        populate_by_name=True,
        str_strip_whitespace=True,
    )


class PlatformSubOptions(GRIOBaseModel):
    """Sub-options customized per social network platform."""

    isThread: Optional[bool] = Field(
        default=False,
        description="Whether output should be formatted as a multi-post thread (X, Threads)",
    )
    isShort: Optional[bool] = Field(
        default=True,
        description="Whether video script is short-form (<60s) or long-form (YouTube, TikTok)",
    )
    subreddit: Optional[str] = Field(
        default=None,
        description="Target subreddit name if platform is Reddit (e.g., 'r/SaaS')",
    )
    mode: Optional[str] = Field(
        default="standard",
        description="Posting mode archetype (e.g., 'standard', 'profile', 'show_hn')",
    )


class PlatformRequest(GRIOBaseModel):
    """Individual platform generation request passed in CampaignInput."""

    platform: str = Field(
        ...,
        description="Target network identifier (e.g., 'reddit', 'x', 'hacker_news')",
    )
    subOptions: Optional[Dict[str, Any]] = Field(
        default=None,
        description="Platform-specific sub-options or overrides",
    )


class CampaignInput(GRIOBaseModel):
    """Inbound campaign generation contract received over stdio from Next.js bridge."""

    topic: str = Field(
        ...,
        min_length=1,
        max_length=2000,
        description="Primary topic, launch summary, or engineering lesson",
    )
    angleStyle: str = Field(
        ...,
        min_length=1,
        max_length=100,
        description="Storytelling angle or tonology (e.g., 'founder_story', 'technical_postmortem')",
    )
    targetAudience: Optional[str] = Field(
        default=None,
        max_length=250,
        description="Intended audience profile (e.g., 'solo SaaS founders', 'systems engineers')",
    )
    platforms: List[PlatformRequest] = Field(
        ...,
        min_length=1,
        description="List of target platforms to generate content cards for",
    )


class CardResult(GRIOBaseModel):
    """
    Standard successful output line emitted over stdio NDJSON to Next.js bridge.
    Matches BridgeCardPayload interface in src/lib/bridge.ts.
    """

    type: str = Field(
        default="card",
        description="Discriminator type for NDJSON stream parser",
    )
    platform: str = Field(
        ...,
        description="Platform identifier for this card",
    )
    formatType: str = Field(
        ...,
        description="Format archetype (e.g., 'narrative', 'video_script', 'thread')",
    )
    content: str = Field(
        ...,
        description="Final platform-adapted, de-slopped content text",
    )
    auditStatus: str = Field(
        default="PASSED",
        description="Anti-slop safety verification status ('PASSED', 'WARN', 'REMEDIATED')",
    )
    auditLogs: Optional[str] = Field(
        default=None,
        description="Diagnostic logs detailing scrubbed clichés, policy edits, or critic remarks",
    )
    charCount: int = Field(
        default=0,
        description="Total character count of the card content",
    )

    @model_validator(mode="before")
    @classmethod
    def populate_char_count(cls, data: Any) -> Any:
        """Automatically calculates character count if omitted or left at default."""
        if isinstance(data, dict):
            content = data.get("content", "")
            if "charCount" not in data or data.get("charCount") in (0, None):
                if isinstance(content, str):
                    data["charCount"] = len(content)
        return data


class CardError(GRIOBaseModel):
    """
    Error payload emitted over stdio NDJSON when a platform generation fails.
    Matches BridgeErrorPayload interface in src/lib/bridge.ts.
    """

    type: str = Field(
        default="card_error",
        description="Discriminator type for NDJSON stream parser",
    )
    platform: str = Field(
        ...,
        description="Platform that encountered an unrecoverable failure",
    )
    error: str = Field(
        ...,
        description="Human-readable error diagnostic message",
    )
    retryable: Optional[bool] = Field(
        default=True,
        description="Indicates whether client may retry this platform generation",
    )


class RefineInput(GRIOBaseModel):
    """Inbound request contract for real-time single-card refinement (refine.py)."""

    platform: str = Field(
        ...,
        description="Platform context for refinement prompt rules",
    )
    action: str = Field(
        ...,
        description="Refinement action ('punchier_hook', 'shorter', 'casual', 'regenerate')",
    )
    currentContent: str = Field(
        ...,
        description="Existing card text to be modified or regenerated",
    )


class RefineOutput(GRIOBaseModel):
    """Outbound result emitted after single-card refinement."""

    contentEdited: str = Field(
        ...,
        description="Refined and de-slopped card text",
    )
    auditStatus: str = Field(
        default="PASSED",
        description="Anti-slop verification status following refinement",
    )
    auditLogs: Optional[str] = Field(
        default=None,
        description="Diagnostic logs detailing modifications made during refinement",
    )
