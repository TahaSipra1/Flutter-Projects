"""
GRIO Python Agent Runtime - Stage 1 Lexical Deslop Engine.
Deterministically scrubs 25+ corporate AI buzzwords, em-dashes, curly quotes,
conversational throat-clearing preambles, binary contrasts, and colon reveals.
Based on SKILLS grio/no-ai-slop/SKILL.md, eval.md, and signs-of-ai-writing.md.
"""

import re
from typing import List, Tuple

# ==============================================================================
# 1. COMPILED BUZZWORDS & CLICHÉ REGEXES
# ==============================================================================

# Contextual drop-in substitutions for common clunky phrases
PHRASE_SUBSTITUTIONS = [
    (re.compile(r"\bdelve\s+into\b", re.IGNORECASE), "examine", "delve into -> examine"),
    (re.compile(r"\bdelving\s+into\b", re.IGNORECASE), "examining", "delving into -> examining"),
    (re.compile(r"\bdive\s+deep\s+into\b", re.IGNORECASE), "examine", "dive deep into -> examine"),
    (re.compile(r"\bdive\s+deep\b", re.IGNORECASE), "dig deeper", "dive deep -> dig deeper"),
    (re.compile(r"\bnavigate\s+the\s+landscape\b", re.IGNORECASE), "operate", "navigate the landscape -> operate"),
    (re.compile(r"\bstands?\s+as\s+a\s+testament\s+to\b", re.IGNORECASE), "proves", "stands as a testament to -> proves"),
    (re.compile(r"\btestament\s+to\b", re.IGNORECASE), "proof of", "testament to -> proof of"),
    (re.compile(r"\bpivotal\s+moment\b", re.IGNORECASE), "turning point", "pivotal moment -> turning point"),
    (re.compile(r"\bleverag(?:e|ing)\b", re.IGNORECASE), "using", "leverage -> use"),
    (re.compile(r"\butiliz(?:e|ing|es|ed)\b", re.IGNORECASE), "using", "utilize -> use"),
    (re.compile(r"\bstreamlin(?:e|ed|ing)\b", re.IGNORECASE), "simplifying", "streamline -> simplify"),
    (re.compile(r"\bfacilitat(?:e|es|ed|ing)\b", re.IGNORECASE), "supporting", "facilitate -> support"),
    (re.compile(r"\bsupercharg(?:e|es|ed|ing)\b", re.IGNORECASE), "accelerating", "supercharge -> accelerate"),
    (re.compile(r"\bparadigm\s+shift\b", re.IGNORECASE), "fundamental change", "paradigm shift -> fundamental change"),
    (re.compile(r"\bgame-?changing\b", re.IGNORECASE), "significant", "game-changing -> significant"),
    (re.compile(r"\bgame-?changer\b", re.IGNORECASE), "major advance", "game-changer -> major advance"),
    (re.compile(r"\bin\s+order\s+to\b", re.IGNORECASE), "to", "in order to -> to"),
    (re.compile(r"\bat\s+the\s+end\s+of\s+the\s+day,?\s*", re.IGNORECASE), "", "removed 'at the end of the day'"),
    (re.compile(r"\bthat\s+being\s+said,?\s*", re.IGNORECASE), "", "removed 'that being said'"),
    (re.compile(r"\bit's\s+worth\s+noting\s+that\s*", re.IGNORECASE), "", "removed 'it's worth noting that'"),
    (re.compile(r"\bit's\s+important\s+to\s+note\s+that\s*", re.IGNORECASE), "", "removed 'it's important to note that'"),
    (re.compile(r"\bfurthermore,?\s*", re.IGNORECASE), "", "removed 'furthermore'"),
    (re.compile(r"\bmoreover,?\s*", re.IGNORECASE), "", "removed 'moreover'"),
    (re.compile(r"\bseamlessly\s*", re.IGNORECASE), "", "removed 'seamlessly'"),
    (re.compile(r"\bseamless\s*", re.IGNORECASE), "", "removed 'seamless'"),
]

# Standalone buzzwords & corporate clichés with boundary matching
BANNED_BUZZWORD_PATTERNS = [
    # Explicit master list from prompt & spec
    (re.compile(r"\bdelve(?:\s+into)?\b", re.IGNORECASE), "delve"),
    (re.compile(r"\bdelving(?:\s+into)?\b", re.IGNORECASE), "delving"),
    (re.compile(r"\bdive\s+deep(?:\s+into)?\b", re.IGNORECASE), "dive deep"),
    (re.compile(r"\bdiving\s+deep(?:\s+into)?\b", re.IGNORECASE), "diving deep"),
    (re.compile(r"\btapestry\b", re.IGNORECASE), "tapestry"),
    (re.compile(r"\btestament\s+to\b", re.IGNORECASE), "testament to"),
    (re.compile(r"\bstands?\s+as\s+a\s+testament\b", re.IGNORECASE), "stands as a testament"),
    (re.compile(r"\btestament\b", re.IGNORECASE), "testament"),
    (re.compile(r"\bbeacon(?:\s+of)?\b", re.IGNORECASE), "beacon"),
    (re.compile(r"\bgame-?changer\b", re.IGNORECASE), "game-changer"),
    (re.compile(r"\bgame-?changing\b", re.IGNORECASE), "game-changing"),
    (re.compile(r"\brevolutioniz(?:e|es|ed|ing)\b", re.IGNORECASE), "revolutionize"),
    (re.compile(r"\brevolutionis(?:e|es|ed|ing)\b", re.IGNORECASE), "revolutionise"),
    (re.compile(r"\bunleash(?:es|ed|ing)?\b", re.IGNORECASE), "unleash"),
    (re.compile(r"\bparamount\b", re.IGNORECASE), "paramount"),
    (re.compile(r"\bpivotal\s+moment\b", re.IGNORECASE), "pivotal moment"),
    (re.compile(r"\bpivotal\b", re.IGNORECASE), "pivotal"),
    (re.compile(r"\bcutting-?edge\b", re.IGNORECASE), "cutting-edge"),
    (re.compile(r"\bseamlessly\b", re.IGNORECASE), "seamlessly"),
    (re.compile(r"\bseamless\b", re.IGNORECASE), "seamless"),
    (re.compile(r"\bfoster(?:s|ed|ing)?\b", re.IGNORECASE), "foster"),
    (re.compile(r"\bleverage(?:s|d|ing)?\b", re.IGNORECASE), "leverage"),
    (re.compile(r"\butiliz(?:e|es|ed|ing)\b", re.IGNORECASE), "utilize"),
    (re.compile(r"\bfacilitat(?:e|es|ed|ing)\b", re.IGNORECASE), "facilitate"),
    (re.compile(r"\bempower(?:s|ed|ing)?\b", re.IGNORECASE), "empower"),
    (re.compile(r"\bstreamlin(?:e|es|ed|ing)\b", re.IGNORECASE), "streamline"),
    (re.compile(r"\brobust\b", re.IGNORECASE), "robust"),
    (re.compile(r"\bparadigm\s+shift(?:s)?\b", re.IGNORECASE), "paradigm shift"),
    (re.compile(r"\btransformative\b", re.IGNORECASE), "transformative"),
    (re.compile(r"\belevat(?:e|es|ed|ing)\b", re.IGNORECASE), "elevate"),
    (re.compile(r"\bembark(?:s|ed|ing)?\b", re.IGNORECASE), "embark"),
    (re.compile(r"\bsupercharg(?:e|es|ed|ing)\b", re.IGNORECASE), "supercharge"),
    (re.compile(r"\bharness(?:es|ed|ing)?(?:\s+the\s+power\s+of)?\b", re.IGNORECASE), "harness"),
    (re.compile(r"\bever-?evolving\b", re.IGNORECASE), "ever-evolving"),
    (re.compile(r"\bmultifaceted\b", re.IGNORECASE), "multifaceted"),
    (re.compile(r"\bmeticulous(?:ly)?\b", re.IGNORECASE), "meticulous"),
    (re.compile(r"\bintricate(?:ly)?\b", re.IGNORECASE), "intricate"),
    (re.compile(r"\bthis\s+is\s+huge\b", re.IGNORECASE), "this is huge"),
    (re.compile(r"\bthis\s+changes\s+everything\b", re.IGNORECASE), "this changes everything"),
    (re.compile(r"\brealm(?:\s+of)?\b", re.IGNORECASE), "realm"),
    (re.compile(r"\bburgeoning\b", re.IGNORECASE), "burgeoning"),
    (re.compile(r"\bholistic(?:ally)?\b", re.IGNORECASE), "holistic"),
    (re.compile(r"\bsynergy\b", re.IGNORECASE), "synergy"),
    (re.compile(r"\bplethora(?:\s+of)?\b", re.IGNORECASE), "plethora"),
    (re.compile(r"\bmyriad(?:\s+of)?\b", re.IGNORECASE), "myriad"),
    (re.compile(r"\bnuances?\b", re.IGNORECASE), "nuances"),
    (re.compile(r"\bvibrant\b", re.IGNORECASE), "vibrant"),
    (re.compile(r"\bspearhead(?:s|ed|ing)?\b", re.IGNORECASE), "spearhead"),
    (re.compile(r"\bresonat(?:e|es|ed|ing)\b", re.IGNORECASE), "resonate"),
    (re.compile(r"\bnavigat(?:e|es|ed|ing)(?:\s+the\s+landscape)?\b", re.IGNORECASE), "navigate the landscape"),
    (re.compile(r"\blandscape\b", re.IGNORECASE), "landscape"),
    (re.compile(r"\bunlock(?:s|ed|ing)?\b", re.IGNORECASE), "unlock"),
    (re.compile(r"\bworld-?class\b", re.IGNORECASE), "world-class"),
    (re.compile(r"\bbest-?in-?class\b", re.IGNORECASE), "best-in-class"),
    (re.compile(r"\bunderscores?\b", re.IGNORECASE), "underscores"),
]

# ==============================================================================
# 2. CONVERSATIONAL THROAT-CLEARING & PREAMBLE PURGERS
# ==============================================================================

PREAMBLE_PATTERNS = [
    # Top-level LLM conversational responses
    (
        re.compile(
            r"^(?:Here\s+(?:is|are)|Here's)\s+(?:a\s+)?(?:post|draft|thread|script|take|look|summary|response|breakdown)\s+(?:for|about|on|to)\b[^\n]*\n*",
            re.IGNORECASE,
        ),
        "Purged LLM introductory preamble",
    ),
    (
        re.compile(
            r"^(?:Sure|Certainly|Of\s+course)[,!.]?\s*(?:here(?:'s|\s+is)[^\n]*)?\n*",
            re.IGNORECASE,
        ),
        "Purged conversational affirmation ('Sure, here is...')",
    ),
    (
        re.compile(
            r"^(?:Let's\s+dive\s+in|Let's\s+get\s+started|Dive\s+right\s+in)[,!.]?\s*\n*",
            re.IGNORECASE,
        ),
        "Purged 'Let's dive in' opener",
    ),
    (
        re.compile(
            r"^(?:In\s+today's\s+(?:fast-paced|rapidly\s+evolving|digital|interconnected|modern)\s+world)[,:]?\s*",
            re.IGNORECASE,
        ),
        "Purged 'In today's fast-paced world' cliché opener",
    ),
    # Line-level throat-clearing openers
    (
        re.compile(
            r"(?m)^(?:Here's\s+the\s+thing|Let\s+me\s+be\s+clear|The\s+uncomfortable\s+truth\s+is|Here's\s+what\s+I\s+mean|I'll\s+be\s+honest)[,:]?\s*",
            re.IGNORECASE,
        ),
        "Purged throat-clearing opener",
    ),
    # Faux-insight setups
    (
        re.compile(
            r"(?m)^(?:This\s+is\s+the\s+part\s+most\s+people\s+skip|What\s+most\s+people\s+get\s+wrong|Here's\s+what\s+nobody\s+tells\s+you|The\s+part\s+everyone\s+misses)[,:]?\s*",
            re.IGNORECASE,
        ),
        "Purged faux-insight setup",
    ),
    # Summary recap endings
    (
        re.compile(
            r"(?m)\n+(?:In\s+conclusion|Ultimately|Overall)[,:]?\s*.*$",
            re.IGNORECASE,
        ),
        "Purged summary recap ending",
    ),
]

# ==============================================================================
# 3. BINARY CONTRAST & COLON REVEAL DETECTORS
# ==============================================================================

BINARY_CONTRAST_PATTERN = re.compile(
    r"(?i)\b(?:this\s+is\s+not|it's\s+not\s+(?:about|just)|the\s+question\s+isn't|it\s+is\s+not\s+(?:about|just))\s+([^.]+?)\.\s*(?:It's|It\s+is|Rather,?\s+it's)\s+([^.]+?\.)",
    re.MULTILINE,
)

COLON_REVEAL_PATTERN = re.compile(
    r"(?i)\b(The\s+(?:key\s+detail|secret|lesson|best\s+part|real\s+problem|catch|hard\s+part|trick|truth))\s*:\s*([^\n.]+)",
    re.MULTILINE,
)

# Smart quote character map
SMART_QUOTE_MAP = {
    "\u201c": '"',  # Left double quotation mark
    "\u201d": '"',  # Right double quotation mark
    "\u2018": "'",  # Left single quotation mark
    "\u2019": "'",  # Right single quotation mark / apostrophe
    "\u00ab": '"',  # Left-pointing double angle quotation mark
    "\u00bb": '"',  # Right-pointing double angle quotation mark
    "\u201a": "'",  # Single low-9 quotation mark
    "\u201b": "'",  # Single high-reversed-9 quotation mark
    "\u201e": '"',  # Double low-9 quotation mark
    "`": "'",        # Backtick quote normalization when used as apostrophe
}

DASH_NORMALIZATION_REGEX = re.compile(r"[\u2014\u2013\u2015]|--")


def normalize_punctuation(text: str) -> Tuple[str, List[str]]:
    """
    Normalizes curly/smart quotes to standard ASCII quotes and converts
    em-dashes (—) and en-dashes (–) to clean hyphens or commas.
    """
    violations: List[str] = []
    cleaned = text

    # 1. Normalize Unicode smart/curly quotes
    has_smart_quotes = any(char in cleaned for char in SMART_QUOTE_MAP)
    if has_smart_quotes:
        for curly, ascii_char in SMART_QUOTE_MAP.items():
            cleaned = cleaned.replace(curly, ascii_char)
        violations.append("Normalized curly/smart quotes to standard ASCII")

    # 2. Normalize em-dashes and en-dashes
    if DASH_NORMALIZATION_REGEX.search(cleaned):
        # Convert dashes with clean spacing
        cleaned = DASH_NORMALIZATION_REGEX.sub(" - ", cleaned)
        # Collapse multiple spaces around hyphens
        cleaned = re.sub(r"\s+-\s+", " - ", cleaned)
        violations.append("Replaced em-dash/en-dash with clean hyphen punctuation")

    return cleaned, violations


def scrub_preambles(text: str) -> Tuple[str, List[str]]:
    """
    Purges conversational throat-clearing, LLM meta-talk, faux-insight setups,
    and lazy summary-recap endings.
    """
    violations: List[str] = []
    cleaned = text

    for pattern, description in PREAMBLE_PATTERNS:
        match = pattern.search(cleaned)
        if match:
            cleaned = pattern.sub("", cleaned)
            violations.append(description)

    return cleaned, violations


def scrub_buzzwords(text: str) -> Tuple[str, List[str]]:
    """
    Scrubs corporate AI buzzwords and replaces clichés with direct human language.
    """
    violations: List[str] = []
    cleaned = text

    # Step A: Apply phrase substitutions first for smoother sentence structure
    for pattern, replacement, label in PHRASE_SUBSTITUTIONS:
        if pattern.search(cleaned):
            cleaned = pattern.sub(replacement, cleaned)
            violations.append(f"Substituted cliché: {label}")

    # Step B: Purge any remaining standalone banned buzzwords
    for pattern, word in BANNED_BUZZWORD_PATTERNS:
        matches = pattern.findall(cleaned)
        if matches:
            cleaned = pattern.sub("", cleaned)
            violations.append(f"Purged banned buzzword '{word}' ({len(matches)}x)")

    return cleaned, violations


def detect_structural_slop(text: str) -> List[str]:
    """
    Detects binary contrasts ('This is not X. It's Y.') and dramatic colon reveals
    ('The key detail: ...'), logging warnings for downstream critic evaluation.
    """
    findings: List[str] = []

    # Check for binary contrasts
    for match in BINARY_CONTRAST_PATTERN.finditer(text):
        snippet = match.group(0).strip()
        findings.append(f"Binary contrast detected: '{snippet[:60]}...'")

    # Check for dramatic colon reveals
    for match in COLON_REVEAL_PATTERN.finditer(text):
        snippet = match.group(0).strip()
        findings.append(f"Colon reveal detected: '{snippet[:60]}...'")

    return findings


def scrub_text(text: str) -> Tuple[str, List[str]]:
    """
    Stage 1 Master Lexical Scrubber.
    Executes the complete deterministic anti-slop cleaning pipeline:
    1. Normalizes curly quotes and em-dashes.
    2. Purges conversational preambles and throat-clearing.
    3. Scrubs 25+ corporate buzzwords and replaces clichés.
    4. Audits binary contrasts and colon reveals.
    5. Cleans and collapses redundant whitespace.

    Returns:
        Tuple[str, List[str]]: (cleaned_text, list_of_violations_fixed)
    """
    if not text or not text.strip():
        return "", []

    all_violations: List[str] = []
    cleaned = text

    # 1. Normalize punctuation (curly quotes, em-dashes)
    cleaned, punct_violations = normalize_punctuation(cleaned)
    all_violations.extend(punct_violations)

    # 2. Purge preambles and throat-clearing
    cleaned, preamble_violations = scrub_preambles(cleaned)
    all_violations.extend(preamble_violations)

    # 3. Scrub buzzwords and clichés
    cleaned, buzzword_violations = scrub_buzzwords(cleaned)
    all_violations.extend(buzzword_violations)

    # 4. Detect structural slop patterns (binary contrasts, colon reveals)
    structural_findings = detect_structural_slop(cleaned)
    all_violations.extend(structural_findings)

    # 5. Clean up spacing and paragraph formatting
    # Collapse multiple inline spaces (preserve newlines)
    cleaned = re.sub(r"[ \t]+", " ", cleaned)
    # Collapse more than two consecutive newlines
    cleaned = re.sub(r"\n{3,}", "\n\n", cleaned)
    # Trim leading/trailing whitespace
    cleaned = cleaned.strip()

    return cleaned, all_violations
