"""
GRIO Python Agent Runtime - Platform Agent Dispatcher.
Resolves platform names to dedicated platform agent generators across all 14 networks:
YouTube, TikTok, Instagram, Reddit, Indie Hackers, Hacker News,
LinkedIn, X, Threads, Facebook, Medium, Quora, Product Hunt, and BetaList.
"""

import importlib
import sys
from typing import Dict, Type

from agents.core.base_agent import BasePlatformAgent
from agents.platforms.betalist import BetaListPlatformAgent
from agents.platforms.facebook import FacebookPlatformAgent
from agents.platforms.hacker_news import HackerNewsPlatformAgent
from agents.platforms.indie_hackers import IndieHackersPlatformAgent
from agents.platforms.instagram import InstagramPlatformAgent
from agents.platforms.linkedin import LinkedInPlatformAgent
from agents.platforms.medium import MediumPlatformAgent
from agents.platforms.product_hunt import ProductHuntPlatformAgent
from agents.platforms.quora import QuoraPlatformAgent
from agents.platforms.reddit import RedditPlatformAgent
from agents.platforms.threads import ThreadsPlatformAgent
from agents.platforms.tiktok import TikTokPlatformAgent
from agents.platforms.x import XPlatformAgent
from agents.platforms.youtube import YouTubePlatformAgent

# Canonical platform normalization aliases
PLATFORM_ALIASES: Dict[str, str] = {
    "hn": "hacker_news",
    "hackernews": "hacker_news",
    "hacker_news": "hacker_news",
    "twitter": "x",
    "x": "x",
    "threads": "threads",
    "reddit": "reddit",
    "subreddits": "reddit",
    "indiehackers": "indie_hackers",
    "indie_hackers": "indie_hackers",
    "facebook": "facebook",
    "fb": "facebook",
    "linkedin": "linkedin",
    "tiktok": "tiktok",
    "instagram": "instagram",
    "ig": "instagram",
    "youtube": "youtube",
    "yt": "youtube",
    "medium": "medium",
    "quora": "quora",
    "producthunt": "product_hunt",
    "product_hunt": "product_hunt",
    "ph": "product_hunt",
    "betalist": "betalist",
}

# Complete 14-platform dedicated agent class registry
PLATFORM_REGISTRY: Dict[str, Type[BasePlatformAgent]] = {
    "youtube": YouTubePlatformAgent,
    "tiktok": TikTokPlatformAgent,
    "instagram": InstagramPlatformAgent,
    "reddit": RedditPlatformAgent,
    "indie_hackers": IndieHackersPlatformAgent,
    "hacker_news": HackerNewsPlatformAgent,
    "linkedin": LinkedInPlatformAgent,
    "x": XPlatformAgent,
    "threads": ThreadsPlatformAgent,
    "facebook": FacebookPlatformAgent,
    "medium": MediumPlatformAgent,
    "quora": QuoraPlatformAgent,
    "product_hunt": ProductHuntPlatformAgent,
    "betalist": BetaListPlatformAgent,
}


def normalize_platform_name(platform_name: str) -> str:
    """
    Normalizes platform name or alias to canonical platform identifier.
    """
    clean_name = platform_name.strip().lower().replace("-", "_")
    return PLATFORM_ALIASES.get(clean_name, clean_name)


def get_platform_agent(platform_name: str) -> BasePlatformAgent:
    """
    Factory resolving dedicated platform agent generator across all 14 networks
    or instantiating a universal persona-driven BasePlatformAgent as fallback.

    1. Checks the static PLATFORM_REGISTRY for registered dedicated agents.
    2. Dynamically attempts to import specialized modules (agents.platforms.<name>).
    3. Falls back to universal BasePlatformAgent.
    """
    canonical_name = normalize_platform_name(platform_name)

    # 1. Registered dedicated platform class
    if canonical_name in PLATFORM_REGISTRY:
        agent_cls = PLATFORM_REGISTRY[canonical_name]
        return agent_cls()

    # 2. Dynamic module discovery fallback
    module_name = f"agents.platforms.{canonical_name}"
    try:
        mod = importlib.import_module(module_name)
        if hasattr(mod, "PlatformAgent"):
            custom_cls = getattr(mod, "PlatformAgent")
            if issubclass(custom_cls, BasePlatformAgent):
                return custom_cls(canonical_name)
        elif hasattr(mod, "get_agent"):
            return mod.get_agent()
    except (ImportError, AttributeError):
        pass
    except Exception as exc:
        sys.stderr.write(
            f"[Platform Dispatcher Warning] Error loading specialized agent for '{canonical_name}' ({exc}); "
            "falling back to BasePlatformAgent.\n"
        )

    # 3. Universal BasePlatformAgent initialized for the canonical platform
    return BasePlatformAgent(platform_name=canonical_name)


__all__ = [
    "get_platform_agent",
    "normalize_platform_name",
    "PLATFORM_ALIASES",
    "PLATFORM_REGISTRY",
    "YouTubePlatformAgent",
    "TikTokPlatformAgent",
    "InstagramPlatformAgent",
    "RedditPlatformAgent",
    "IndieHackersPlatformAgent",
    "HackerNewsPlatformAgent",
    "LinkedInPlatformAgent",
    "XPlatformAgent",
    "ThreadsPlatformAgent",
    "FacebookPlatformAgent",
    "MediumPlatformAgent",
    "QuoraPlatformAgent",
    "ProductHuntPlatformAgent",
    "BetaListPlatformAgent",
]
