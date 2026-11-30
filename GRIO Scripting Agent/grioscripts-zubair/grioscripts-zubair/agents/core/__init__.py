"""
GRIO Python Agent Core Package.
Exposes dynamic persona and skill loading, prompt composition, and the 3-stage
safety & anti-slop engine (deslop, policy, critic).
"""

from .base_agent import BasePlatformAgent
from .critic import evaluate_and_refine
from .deslop import scrub_text
from .loader import (
    compose_system_prompt,
    get_platform_system_prompt,
    load_agent_persona,
    load_skill,
)
from .policy import enforce_policy

__all__ = [
    # Base Platform Agent
    "BasePlatformAgent",
    # Dynamic loader & prompt composition
    "load_agent_persona",
    "load_skill",
    "compose_system_prompt",
    "get_platform_system_prompt",
    # 3-Stage Safety & Quality Engine
    "scrub_text",
    "enforce_policy",
    "evaluate_and_refine",
]

