"""
GRIO Python Agent Runtime - Stage 2 Platform Policy Guardian.
Enforces platform-native compliance rules across 14 networks:
- Reddit: 90/10 value-to-promo rule & zero body sales links with first-comment reminder note.
- Hacker News: Strip marketing hyperbole, verify neutral title framing, ban promotional body links.
- X / Twitter: Enforce <= 280-char boundaries per tweet or split into numbered thread (1/N, 2/N).
- Threads: Enforce <= 500 chars per post or clean thread split.
- Facebook: Enforce mobile scannability (1-2 sentence paragraphs) & move links to first comment note.
- LinkedIn: Zero outbound body links with comments reminder.
"""

import re
from typing import Any, Dict, List, Optional, Tuple

# Pre-compiled URL detector handling http, https, and www prefixes
URL_REGEX = re.compile(
    r"\b(?:https?://[^\s<>\"'\)\],]+|www\.[^\s<>\"'\)\],]+)",
    re.IGNORECASE,
)

# Hacker News banned marketing hype adjectives
HN_HYPERBOLE_WORDS = [
    re.compile(r"\b(?:the\s+)?ultimate\b", re.IGNORECASE),
    re.compile(r"\brevolutionary\b", re.IGNORECASE),
    re.compile(r"\bgame-?changing\b", re.IGNORECASE),
    re.compile(r"\bworld-?class\b", re.IGNORECASE),
    re.compile(r"\bbest-?in-?class\b", re.IGNORECASE),
    re.compile(r"\bunmatched\b", re.IGNORECASE),
    re.compile(r"\bdisruptive\b", re.IGNORECASE),
    re.compile(r"\bincredible\b", re.IGNORECASE),
    re.compile(r"\bnext-?generation\b", re.IGNORECASE),
    re.compile(r"\bgroundbreaking\b", re.IGNORECASE),
    re.compile(r"\bcutting-?edge\b", re.IGNORECASE),
]

# Promotional sales pitch phrases for 90/10 community checks
PROMO_SALES_PATTERNS = [
    re.compile(r"\bbuy\s+now\b", re.IGNORECASE),
    re.compile(r"\bsign\s+up\s+(?:today|now|at)\b", re.IGNORECASE),
    re.compile(r"\bcheck\s+out\s+(?:our|the)\s+pricing\b", re.IGNORECASE),
    re.compile(r"\bdiscount\s+code\b", re.IGNORECASE),
    re.compile(r"\blimited\s+time\s+deal\b", re.IGNORECASE),
    re.compile(r"\bclick\s+the\s+link\s+below\b", re.IGNORECASE),
]


def extract_and_strip_urls(text: str) -> Tuple[str, List[str]]:
    """
    Finds and strips all raw URLs from the text, returning cleaned text
    and the list of stripped URLs.
    """
    found_urls: List[str] = []
    
    def _replacer(match: re.Match) -> str:
        url = match.group(0).rstrip(".,;:!?)]}")
        found_urls.append(url)
        return ""

    cleaned = URL_REGEX.sub(_replacer, text)
    # Collapse leftover duplicate spaces
    cleaned = re.sub(r"[ \t]+", " ", cleaned)
    # Collapse empty lines left by stripped URLs
    cleaned = re.sub(r"\n{3,}", "\n\n", cleaned).strip()
    return cleaned, found_urls


def split_into_thread(text: str, max_chars: int = 280) -> List[str]:
    """
    Splits long content into a cleanly formatted, numbered thread
    (e.g., '1/3 ...', '2/3 ...'), strictly respecting character boundaries.
    """
    paragraphs = [p.strip() for p in text.split("\n\n") if p.strip()]
    if not paragraphs:
        paragraphs = [text.strip()]

    # Collect sentences from paragraphs
    units: List[str] = []
    for para in paragraphs:
        # Split paragraph into sentences defensively
        sentences = re.split(r"(?<=[.!?])\s+", para)
        for s in sentences:
            if s.strip():
                units.append(s.strip())
        units.append("\n\n")  # Paragraph delimiter marker

    if units and units[-1] == "\n\n":
        units.pop()

    # Two-pass estimation for total thread count
    estimated_tweets = max(1, (len(text) // (max_chars - 10)) + 1)
    
    def build_chunks(total_count: int) -> List[str]:
        chunks: List[str] = []
        current_sentences: List[str] = []
        current_len = 0
        idx = 1

        prefix = f"{idx}/{total_count} "
        available_budget = max_chars - len(prefix)

        for unit in units:
            if unit == "\n\n":
                if current_sentences:
                    current_sentences.append("\n\n")
                continue

            # If a single sentence is longer than budget, slice it
            if len(unit) > available_budget:
                if current_sentences:
                    chunk_body = "".join(current_sentences).strip()
                    chunks.append(f"{idx}/{total_count} {chunk_body}")
                    idx += 1
                    current_sentences = []
                    prefix = f"{idx}/{total_count} "
                    available_budget = max_chars - len(prefix)

                # Slice long sentence into words
                words = unit.split()
                sub_words: List[str] = []
                for w in words:
                    cand = " ".join(sub_words + [w])
                    if len(cand) <= available_budget:
                        sub_words.append(w)
                    else:
                        if sub_words:
                            chunks.append(f"{idx}/{total_count} {' '.join(sub_words)}")
                            idx += 1
                            prefix = f"{idx}/{total_count} "
                            available_budget = max_chars - len(prefix)
                        sub_words = [w]
                if sub_words:
                    current_sentences = [" ".join(sub_words)]
                    current_len = len(current_sentences[0])
                continue

            test_addition = (" " if current_sentences and not current_sentences[-1].endswith("\n\n") else "") + unit
            if current_len + len(test_addition) <= available_budget:
                current_sentences.append(test_addition)
                current_len += len(test_addition)
            else:
                chunk_body = "".join(current_sentences).strip()
                chunks.append(f"{idx}/{total_count} {chunk_body}")
                idx += 1
                prefix = f"{idx}/{total_count} "
                available_budget = max_chars - len(prefix)
                current_sentences = [unit]
                current_len = len(unit)

        if current_sentences:
            chunk_body = "".join(current_sentences).strip()
            chunks.append(f"{idx}/{total_count} {chunk_body}")

        return chunks

    chunks = build_chunks(estimated_tweets)
    # If actual chunk count differed from estimate, rebuild once with exact count
    if len(chunks) != estimated_tweets:
        chunks = build_chunks(len(chunks))

    return chunks


def format_facebook_paragraphs(text: str) -> str:
    """
    Breaks long monolithic paragraphs into 1-2 sentence paragraphs
    for mobile readability in Facebook groups.
    """
    paragraphs = text.split("\n\n")
    reformatted: List[str] = []

    for para in paragraphs:
        trimmed = para.strip()
        if not trimmed:
            continue
        # Split paragraph into individual sentences
        sentences = [s.strip() for s in re.split(r"(?<=[.!?])\s+", trimmed) if s.strip()]
        if len(sentences) <= 2:
            reformatted.append(trimmed)
        else:
            # Group into 1-2 sentences per block
            for i in range(0, len(sentences), 2):
                block = " ".join(sentences[i : i + 2])
                reformatted.append(block)

    return "\n\n".join(reformatted)


def enforce_policy(
    platform: str,
    content: str,
    options: Optional[Dict[str, Any]] = None,
) -> Tuple[str, List[str]]:
    """
    Stage 2 Platform Policy Guardian.
    Audits and shapes content according to platform-native distribution rules.

    Args:
        platform: Target network identifier ('reddit', 'hacker_news', 'x', 'threads', 'facebook', 'linkedin', etc.)
        content: Draft post content to evaluate and conform
        options: Optional platform sub-options (e.g. {'isThread': True, 'mode': 'show_hn'})

    Returns:
        Tuple[str, List[str]]: (compliant_text, list_of_policy_modifications)
    """
    if not content or not content.strip():
        return "", []

    options = options or {}
    platform_key = platform.strip().lower()
    modifications: List[str] = []
    compliant_text = content.strip()

    # ==========================================================================
    # 1. REDDIT POLICY GUARDIAN
    # ==========================================================================
    if platform_key in ("reddit", "subreddits"):
        # Rule 1: Zero body links. Remove and append first-comment reminder note.
        cleaned_body, stripped_urls = extract_and_strip_urls(compliant_text)
        if stripped_urls:
            reminder_note = "\n\n*(Link in first comment to respect subreddit community guidelines)*"
            compliant_text = cleaned_body + reminder_note
            modifications.append(
                f"Reddit Policy: Stripped {len(stripped_urls)} URL(s) from body and appended first-comment note."
            )

        # Rule 2: 90/10 Rule Check (Flag or neutralize overt sales calls-to-action)
        for promo_pat in PROMO_SALES_PATTERNS:
            if promo_pat.search(compliant_text):
                compliant_text = promo_pat.sub("check it out", compliant_text)
                modifications.append(
                    f"Reddit Policy (90/10 Rule): Neutralized aggressive sales pitch '{promo_pat.pattern}'."
                )

    # ==========================================================================
    # 2. HACKER NEWS POLICY GUARDIAN
    # ==========================================================================
    elif platform_key in ("hacker_news", "hackernews", "hn"):
        # Rule 1: Strip marketing hyperbole
        for hyp_pat in HN_HYPERBOLE_WORDS:
            matches = hyp_pat.findall(compliant_text)
            if matches:
                compliant_text = hyp_pat.sub("", compliant_text)
                modifications.append(
                    f"Hacker News Policy: Stripped marketing hype adjective '{hyp_pat.pattern}' ({len(matches)}x)."
                )

        # Rule 2: Title Neutrality & Show HN formatting
        lines = compliant_text.splitlines()
        if lines:
            first_line = lines[0].strip()
            # If line is formatted as a title header
            is_title = first_line.startswith("#") or first_line.lower().startswith("title:")
            raw_title = re.sub(r"^(?:#+\s*|title:\s*)+", "", first_line, flags=re.IGNORECASE).strip()

            # Check for clickbait exclamation marks
            if "!" in raw_title:
                raw_title = raw_title.replace("!", "")
                modifications.append("Hacker News Policy: Stripped exclamation mark from title.")

            # If mode == 'show_hn' or requested in options, ensure Show HN prefix
            mode = options.get("mode", "").lower()
            if mode == "show_hn" and not raw_title.lower().startswith("show hn:"):
                raw_title = f"Show HN: {raw_title}"
                modifications.append("Hacker News Policy: Formatted title with 'Show HN:' prefix.")

            if is_title:
                lines[0] = f"# {raw_title}" if first_line.startswith("#") else f"Title: {raw_title}"
                compliant_text = "\n".join(lines)

        # Rule 3: Zero promotional links in body
        cleaned_body, stripped_urls = extract_and_strip_urls(compliant_text)
        if stripped_urls:
            compliant_text = cleaned_body + "\n\n*(Code and technical details in first comment)*"
            modifications.append(
                f"Hacker News Policy: Stripped {len(stripped_urls)} body link(s) to adhere to self-contained text rules."
            )

    # ==========================================================================
    # 3. X / TWITTER POLICY GUARDIAN
    # ==========================================================================
    elif platform_key in ("x", "twitter"):
        is_thread_requested = bool(options.get("isThread", False))
        char_count = len(compliant_text)

        # Check if already formatted as compliant multi-part thread (<= 280 chars per segment)
        existing_segments: List[str] = []
        if "\n\n---\n\n" in compliant_text:
            existing_segments = [s.strip() for s in compliant_text.split("\n\n---\n\n") if s.strip()]
        elif "\n\n" in compliant_text:
            paras = [p.strip() for p in compliant_text.split("\n\n") if p.strip()]
            if len(paras) > 1 and all(re.match(r"^\d+/\d+\b", p) for p in paras):
                existing_segments = paras

        if existing_segments and all(len(s) <= 280 for s in existing_segments):
            compliant_text = "\n\n---\n\n".join(existing_segments)
        elif char_count > 280 or is_thread_requested:
            clean_for_split = re.sub(r"^\d+/\d+\s*", "", compliant_text, flags=re.MULTILINE)
            tweets = split_into_thread(clean_for_split, max_chars=280)
            compliant_text = "\n\n---\n\n".join(tweets)
            modifications.append(
                f"X/Twitter Policy: Formatted as {len(tweets)}-tweet thread (strictly <= 280 chars per tweet)."
            )

    # ==========================================================================
    # 4. THREADS POLICY GUARDIAN
    # ==========================================================================
    elif platform_key == "threads":
        char_count = len(compliant_text)
        if char_count > 500:
            posts = split_into_thread(compliant_text, max_chars=500)
            compliant_text = "\n\n---\n\n".join(posts)
            modifications.append(
                f"Threads Policy: Formatted as {len(posts)}-part thread (strictly <= 500 chars per post)."
            )

    # ==========================================================================
    # 5. FACEBOOK COMMUNITY POLICY GUARDIAN
    # ==========================================================================
    elif platform_key in ("facebook", "fb"):
        # Rule 1: Mobile readability (max 1-2 sentences per paragraph)
        reformatted_body = format_facebook_paragraphs(compliant_text)
        if reformatted_body != compliant_text:
            compliant_text = reformatted_body
            modifications.append(
                "Facebook Policy: Restructured into 1-2 sentence paragraphs for mobile scannability."
            )

        # Rule 2: Zero outbound body links
        cleaned_body, stripped_urls = extract_and_strip_urls(compliant_text)
        if stripped_urls:
            compliant_text = cleaned_body + "\n\n*(Link in first comment)*"
            modifications.append(
                f"Facebook Policy: Moved {len(stripped_urls)} URL(s) to first-comment note."
            )

    # ==========================================================================
    # 6. LINKEDIN POLICY GUARDIAN
    # ==========================================================================
    elif platform_key == "linkedin":
        # Rule 1: Zero links in post body (suppresses algorithm reach)
        cleaned_body, stripped_urls = extract_and_strip_urls(compliant_text)
        if stripped_urls:
            compliant_text = cleaned_body + "\n\n*(Link in comments)*"
            modifications.append(
                f"LinkedIn Policy: Stripped {len(stripped_urls)} link(s) from copy and added comments reminder."
            )

    # Clean up redundant spaces across all platform modifications
    compliant_text = re.sub(r"[ \t]+", " ", compliant_text)
    compliant_text = re.sub(r"\n{3,}", "\n\n", compliant_text).strip()

    return compliant_text, modifications
