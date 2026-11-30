"""
GRIO Python Agent Runtime - Dynamic Persona and Skill Loader.
Parses YAML frontmatter and Markdown instructions from agentsGRIO/ and SKILLS grio/
with hot-reload support (no stale in-memory caching).
"""

import os
import re
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional
import yaml

# Base directory resolution
_PROJECT_ROOT = Path(__file__).resolve().parent.parent.parent
AGENTS_DIR = Path(
    os.getenv("GRIO_AGENTS_DIR", str(_PROJECT_ROOT / "agentsGRIO"))
).resolve()
SKILLS_DIR = Path(
    os.getenv("GRIO_SKILLS_DIR", str(_PROJECT_ROOT / "SKILLS grio"))
).resolve()

# Canonical 14-Platform to Persona Blueprint Mapping (docs/05-adk-agents-spec.md Section 3)
PLATFORM_PERSONA_MAP: Dict[str, str] = {
    "reddit": "marketing-reddit-community-builder.md",
    "indie_hackers": "marketing-indie-hackers-builder.md",
    "indiehackers": "marketing-indie-hackers-builder.md",
    "hacker_news": "marketing-hacker-news-specialist.md",
    "hackernews": "marketing-hacker-news-specialist.md",
    "hn": "marketing-hacker-news-specialist.md",
    "facebook": "marketing-facebook-community-strategist.md",
    "fb": "marketing-facebook-community-strategist.md",
    "linkedin": "marketing-linkedin-content-creator.md",
    "x": "marketing-twitter-engager.md",
    "twitter": "marketing-twitter-engager.md",
    "threads": "marketing-twitter-engager.md",
    "tiktok": "marketing-tiktok-strategist.md",
    "instagram": "marketing-instagram-curator.md",
    "ig": "marketing-instagram-curator.md",
    "youtube": "marketing-content-creator.md",
    "yt": "marketing-content-creator.md",
    "medium": "marketing-content-creator.md",
    "quora": "marketing-content-creator.md",
    "product_hunt": "marketing-growth-hacker.md",
    "producthunt": "marketing-growth-hacker.md",
    "ph": "marketing-growth-hacker.md",
    "betalist": "marketing-growth-hacker.md",
}

# Canonical 14-Platform Assigned Skills Mapping (docs/05-adk-agents-spec.md Section 3)
PLATFORM_SKILLS_MAP: Dict[str, List[str]] = {
    "reddit": ["storytelling", "no-ai-slop"],
    "indie_hackers": ["storytelling", "growth-log", "no-ai-slop"],
    "indiehackers": ["storytelling", "growth-log", "no-ai-slop"],
    "hacker_news": ["no-ai-slop"],
    "hackernews": ["no-ai-slop"],
    "hn": ["no-ai-slop"],
    "facebook": ["storytelling", "no-ai-slop"],
    "fb": ["storytelling", "no-ai-slop"],
    "linkedin": ["no-ai-slop"],
    "x": ["x-api", "no-ai-slop"],
    "twitter": ["x-api", "no-ai-slop"],
    "threads": ["no-ai-slop"],
    "tiktok": ["video-scripting", "no-ai-slop"],
    "instagram": ["video-scripting", "no-ai-slop"],
    "ig": ["video-scripting", "no-ai-slop"],
    "youtube": ["video-scripting", "seo", "no-ai-slop"],
    "yt": ["video-scripting", "seo", "no-ai-slop"],
    "medium": ["storytelling", "seo", "no-ai-slop"],
    "quora": ["storytelling", "seo", "no-ai-slop"],
    "product_hunt": ["marketing-campaign", "no-ai-slop"],
    "producthunt": ["marketing-campaign", "no-ai-slop"],
    "ph": ["marketing-campaign", "no-ai-slop"],
    "betalist": ["marketing-campaign", "no-ai-slop"],
}


def _resolve_persona_filepath(filename_or_platform: str) -> Path:
    """
    Defensively resolves a filename or platform name to an existing .md file in AGENTS_DIR.
    Supports fuzzy platform aliases and case-insensitive matching.
    """
    query = filename_or_platform.strip()
    query_lower = query.lower()

    # 1. Direct platform alias lookup
    if query_lower in PLATFORM_PERSONA_MAP:
        candidate = AGENTS_DIR / PLATFORM_PERSONA_MAP[query_lower]
        if candidate.is_file():
            return candidate

    # 2. Direct filename check (as provided)
    exact_candidate = AGENTS_DIR / query
    if exact_candidate.is_file():
        return exact_candidate

    # 3. Direct filename with .md appended
    if not query_lower.endswith(".md"):
        candidate_with_ext = AGENTS_DIR / f"{query}.md"
        if candidate_with_ext.is_file():
            return candidate_with_ext

    # 4. Normalized variations (underscores <-> hyphens)
    query_hyphenated = query_lower.replace("_", "-")
    candidate_hyphenated = AGENTS_DIR / (
        query_hyphenated if query_hyphenated.endswith(".md") else f"{query_hyphenated}.md"
    )
    if candidate_hyphenated.is_file():
        return candidate_hyphenated

    # 5. Fuzzy scan across all markdown files in AGENTS_DIR
    if AGENTS_DIR.is_dir():
        files = list(AGENTS_DIR.glob("*.md"))
        token = query_hyphenated.replace(".md", "")

        # Look for token as a distinct word in filename
        for f in files:
            stem = f.stem.lower()
            if stem == token or token in stem.split("-"):
                return f

        # Fallback substring match
        for f in files:
            if token in f.stem.lower():
                return f

    raise FileNotFoundError(
        f"Agent persona blueprint not found for '{filename_or_platform}'. "
        f"Searched directory: {AGENTS_DIR}"
    )


def _resolve_skill_filepath(skill_name: str) -> Path:
    """
    Defensively resolves a skill name to its corresponding SKILL.md file in SKILLS_DIR.
    """
    clean_name = skill_name.strip().lower().replace("_", "-")

    # 1. Standard structure: SKILLS grio/<skill_name>/SKILL.md
    primary_candidate = SKILLS_DIR / clean_name / "SKILL.md"
    if primary_candidate.is_file():
        return primary_candidate

    # 2. Case-preserving lookup
    original_candidate = SKILLS_DIR / skill_name.strip() / "SKILL.md"
    if original_candidate.is_file():
        return original_candidate

    # 3. Fuzzy directory match
    if SKILLS_DIR.is_dir():
        for d in SKILLS_DIR.iterdir():
            if d.is_dir() and (d.name.lower() == clean_name or clean_name in d.name.lower()):
                skill_file = d / "SKILL.md"
                if skill_file.is_file():
                    return skill_file

    raise FileNotFoundError(
        f"Platform skill not found for '{skill_name}'. "
        f"Expected path: {SKILLS_DIR / clean_name / 'SKILL.md'}"
    )


def _parse_frontmatter(raw_yaml: str, source_name: str) -> Dict[str, Any]:
    """
    Parses YAML frontmatter using yaml.safe_load, with a defensive fallback
    to line-by-line key-value parsing if YAML contains unquoted colons in text fields.
    """
    try:
        parsed = yaml.safe_load(raw_yaml)
        if isinstance(parsed, dict):
            return parsed
    except yaml.YAMLError as yerr:
        sys.stderr.write(
            f"[Loader Diagnostic] Standard YAML parse failed for {source_name} ({yerr}); "
            "attempting defensive line-by-line recovery.\n"
        )

    # Defensive line-by-line recovery for informal markdown frontmatter
    data: Dict[str, Any] = {}
    for line in raw_yaml.splitlines():
        trimmed = line.strip()
        if not trimmed or trimmed.startswith("#"):
            continue
        parts = trimmed.split(":", 1)
        if len(parts) == 2:
            key = parts[0].strip()
            val = parts[1].strip()
            if (val.startswith('"') and val.endswith('"')) or (
                val.startswith("'") and val.endswith("'")
            ):
                val = val[1:-1]
            data[key] = val
    return data


def load_agent_persona(filename_or_platform: str) -> Dict[str, Any]:
    """
    Loads an agent persona from agentsGRIO/, parses its YAML frontmatter,
    and extracts clean markdown instructions.

    Features hot-reload: reads directly from disk without persistent in-memory caching.
    """
    filepath = _resolve_persona_filepath(filename_or_platform)

    try:
        with open(filepath, "r", encoding="utf-8") as f:
            content = f.read()
    except Exception as exc:
        sys.stderr.write(
            f"[Loader Error] Failed to read persona file {filepath}: {exc}\n"
        )
        raise

    # Extract YAML frontmatter delimited by `---`
    match = re.match(r"^---\s*\r?\n(.*?)\r?\n---\s*\r?\n(.*)$", content, re.DOTALL)
    if not match:
        return {
            "name": filepath.stem,
            "frontmatter": {},
            "instructions": content.strip(),
            "raw_markdown": content,
            "filepath": str(filepath),
        }

    frontmatter_raw = match.group(1)
    body_markdown = match.group(2).strip()
    frontmatter = _parse_frontmatter(frontmatter_raw, filepath.name)
    persona_name = frontmatter.get("name", filepath.stem)

    return {
        "name": str(persona_name),
        "frontmatter": frontmatter,
        "instructions": body_markdown,
        "raw_markdown": content,
        "filepath": str(filepath),
    }


def load_skill(skill_name: str) -> Dict[str, Any]:
    """
    Loads a skill definition from SKILLS grio/<skill_name>/SKILL.md,
    parses its YAML frontmatter, and extracts markdown instructions.

    Features hot-reload: reads directly from disk without persistent in-memory caching.
    """
    filepath = _resolve_skill_filepath(skill_name)

    try:
        with open(filepath, "r", encoding="utf-8") as f:
            content = f.read()
    except Exception as exc:
        sys.stderr.write(
            f"[Loader Error] Failed to read skill file {filepath}: {exc}\n"
        )
        raise

    match = re.match(r"^---\s*\r?\n(.*?)\r?\n---\s*\r?\n(.*)$", content, re.DOTALL)
    if not match:
        return {
            "name": filepath.parent.name,
            "frontmatter": {},
            "instructions": content.strip(),
            "raw_markdown": content,
            "filepath": str(filepath),
        }

    frontmatter_raw = match.group(1)
    body_markdown = match.group(2).strip()
    frontmatter = _parse_frontmatter(frontmatter_raw, filepath.name)
    skill_title = frontmatter.get("name", filepath.parent.name)

    return {
        "name": str(skill_title),
        "frontmatter": frontmatter,
        "instructions": body_markdown,
        "raw_markdown": content,
        "filepath": str(filepath),
    }


def compose_system_prompt(
    persona_name: str,
    skill_names: Optional[List[str]] = None,
    custom_instructions: str = "",
) -> str:
    """
    Composes an integrated system prompt combining:
    1. Base Agent Persona instructions from agentsGRIO/
    2. Assigned Skill directives & rubrics from SKILLS grio/
    3. Platform-specific execution rules and constraints

    Dynamically assembled on each call for immediate hot-reload support.
    """
    persona_data = load_agent_persona(persona_name)
    prompt_sections: List[str] = []

    # 1. Persona Header & Instructions
    persona_title = persona_data["frontmatter"].get("name", persona_data["name"])
    vibe = persona_data["frontmatter"].get("vibe")
    description = persona_data["frontmatter"].get("description")

    header_block = [f"# AGENT PERSONA: {persona_title.upper()}"]
    if description:
        header_block.append(f"> {description}")
    if vibe:
        header_block.append(f"> **Vibe**: {vibe}")

    prompt_sections.append("\n".join(header_block))
    prompt_sections.append(persona_data["instructions"])

    # 2. Assigned Skills
    if skill_names:
        skill_blocks: List[str] = ["# ASSIGNED PLATFORM SKILLS & QUALITY RUBRICS"]
        for s_name in skill_names:
            try:
                skill_data = load_skill(s_name)
                s_title = skill_data["frontmatter"].get("name", skill_data["name"])
                skill_blocks.append(f"## Skill Module: {s_title}\n{skill_data['instructions']}")
            except Exception as exc:
                sys.stderr.write(
                    f"[Loader Warning] Skipping missing skill '{s_name}': {exc}\n"
                )
        if len(skill_blocks) > 1:
            prompt_sections.append("\n\n---\n\n".join(skill_blocks))

    # 3. Custom Platform Directives
    if custom_instructions and custom_instructions.strip():
        prompt_sections.append(
            f"# PLATFORM-SPECIFIC EXECUTION DIRECTIVES\n{custom_instructions.strip()}"
        )

    return "\n\n---\n\n".join(prompt_sections)


def get_platform_system_prompt(
    platform: str,
    custom_instructions: str = "",
) -> str:
    """
    Convenience factory to compose a complete system prompt for any of the 14 platforms
    using default personas and assigned skills from the master specification.
    """
    platform_key = platform.strip().lower()
    persona_file = PLATFORM_PERSONA_MAP.get(platform_key, platform)
    default_skills = PLATFORM_SKILLS_MAP.get(platform_key, ["no-ai-slop"])

    return compose_system_prompt(
        persona_name=persona_file,
        skill_names=default_skills,
        custom_instructions=custom_instructions,
    )
