# 📡 14 Platform Pipelines Matrix

Every platform generator inherits from BasePlatformAgent and implements platform-native formatting, dynamic prompt blueprints, defensive subOption handling, offline fallback generation, and 3-stage anti-slop safety verification:

| # | Platform | Format Archetype | Dedicated Persona File | Primary Skills | Key Rules & Constraints |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | **YouTube** | ideo_script | marketing-content-creator.md | ideo-scripting, seo | 9-beat retention flow (<60s Shorts or Long-Form chapters with timestamps) |
| 2 | **TikTok** | ideo_script | marketing-tiktok-strategist.md | ideo-scripting | 0-3s hook, voiceover pacing, OST cues, loop CTA |
| 3 | **Instagram** | ideo_script / carousel | marketing-instagram-curator.md | ideo-scripting, crosspost | Reels visual/audio cues or 6-slide carousel breakdown + caption |
| 4 | **Reddit** | 
arrative | marketing-reddit-community-builder.md | storytelling | 90/10 value rule, zero body links, authentic vulnerability |
| 5 | **Indie Hackers** | growth_log | marketing-indie-hackers-builder.md | growth-log | Transparent MRR/metric receipts, ugly truths before wins, peer ending |
| 6 | **Hacker News** | show_hn | marketing-hacker-news-specialist.md | 
o-ai-slop | Canonical 8-Stage Flow, neutral Show HN title, zero marketing fluff |
| 7 | **LinkedIn** | insight | marketing-linkedin-content-creator.md | 
o-ai-slop | Canonical THBM Method (Hook <=140 chars, Media Pairing tag, zero body links) |
| 8 | **X / Twitter** | 	hread / post | marketing-twitter-engager.md | x-api | <= 280 chars per tweet, numbered 1/N threads, high density |
| 9 | **Threads** | conversation | marketing-twitter-engager.md | 
o-ai-slop | Conversational, relaxed cadence, <= 500 chars, zero hashtag spam |
| 10 | **Facebook** | community_post | marketing-facebook-community-strategist.md | storytelling | Mobile scannability (1-2 sentences per paragraph), zero body links |
| 11 | **Medium** | essay | marketing-content-creator.md | storytelling, seo | 1,200-2,000 words multi-act reflective essay, markdown subheadings |
| 12 | **Quora** | qa_answer | marketing-content-creator.md | storytelling | Direct tactical answer first, followed by empirical case study |
| 13 | **Product Hunt** | launch_directory | marketing-growth-hacker.md | marketing-campaign | Tagline <60 chars, Maker first comment, problem-solution pitch |
| 14 | **BetaList** | eta_pitch | marketing-growth-hacker.md | marketing-campaign | Value proposition summary, target early adopter profile, early tester ask |

---

## 🟢 Implementation Status
- **100% COMPLETE & VERIFIED** across all 14 platforms.
- Registered in gents/platforms/__init__.py.
- Verified with parallel orchestrator execution (scratch/test_platforms_batch1.py and scratch/test_platforms_batch2.py).
