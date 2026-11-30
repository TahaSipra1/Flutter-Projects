# 🛡️ 3-Stage Anti-Slop Engine

GRIO implements a 3-layer deterministic quality firewall before emitting any card to the user:

## Stage 1: Lexical Scrubber (gents/core/deslop.py)
- **Ban-List:** Purges 25+ corporate buzzwords (*delve, navigate, testament, tapestry, spearhead, game-changer, seamlessly, elevate, unlock, beacon, foster, resonate, burgeoning, revolutionized, holistic, pivotal, synergy, paramount, landscape, embark, unleash, vibrant, plethora, nuances, leverage, utilize, streamline, robust, cutting-edge*).
- **Punctuation:** Bans em-dashes (—) and en-dashes (–), replacing them with clean hyphens.
- **Normalizer:** Replaces Windows smart curly quotes (“”‘’«») with clean ASCII quotes.
- **Preamble Purger:** Eliminates conversational AI throat-clearing (*"Here is a post...", "In today's fast-paced digital world...", "Let's dive in..."*).
- **Contract:** scrub_text(text: str) -> Tuple[str, List[str]] (returns cleaned text and list of scrubbed violations).

## Stage 2: Policy Compliance Auditor (gents/core/policy.py)
- **Reddit / Hacker News:** Strips body URLs and converts them to first-comment reminders (*"(Link in first comment to respect subreddit community guidelines)"*).
- **Hacker News:** Enforces neutral "Show HN:" title framing, strips marketing hyperbole adjectives, removes exclamation marks.
- **X / Twitter:** Enforces $\le 280$ characters per post or structures numbered threads (1/3 ..., 2/3 ..., 3/3 ...) separated by ---.
- **Threads:** Enforces $\le 500$ characters.
- **Facebook:** Enforces mobile paragraph spacing (max 1-2 sentences per paragraph), moves body URLs to comments.
- **Contract:** enforce_policy(platform: str, content: str, options: Optional[Dict[str, Any]] = None) -> Tuple[str, List[str]].

## Stage 3: Cynical Hostile Critic (gents/core/critic.py)
- Evaluates against the 45-point eval.md checklist from SKILLS grio/no-ai-slop/.
- Flags binary contrast clichés (*"This is not X. It's Y."*) and colon reveals (*"The secret: ..."*).
- Checks format rubrics: LinkedIn THBM method, Hacker News 8-stage flow, Storytelling 11-stage arc, Video 9-beat flow.
- Auto-redrafts with OpenAI if severe slop is detected (max 2 attempts); falls back to procedural remediation offline.
- **Contract:** sync def evaluate_and_refine(platform: str, content: str, attempt: int = 1) -> Tuple[str, str, List[str]] (returns cleaned text, auditStatus PASSED | WARN | REMEDIATED, and auditLogs).

---

## 🟢 Implementation Status
- Complete & tested on disk (scratch/test_stage5_engine.py).
- 100% test pass rate with zero runtime exceptions.
- Re-exported cleanly from gents.core.
