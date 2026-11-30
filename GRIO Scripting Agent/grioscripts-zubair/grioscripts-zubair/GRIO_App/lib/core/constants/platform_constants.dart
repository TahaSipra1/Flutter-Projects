import '../../models/platform_config.dart';
import '../theme/grio_colors.dart';

/// Complete configuration for all 14 GRIO AI platform generators,
/// matching src/components/studio/types.ts and agents/platforms/*.py.
class PlatformConstants {
  PlatformConstants._();

  static const List<CategoryTabItem> categories = [
    CategoryTabItem(id: PlatformCategory.all, label: 'All'),
    CategoryTabItem(id: PlatformCategory.video, label: 'Video'),
    CategoryTabItem(id: PlatformCategory.communities, label: 'Communities'),
    CategoryTabItem(id: PlatformCategory.micro, label: 'Micro'),
    CategoryTabItem(id: PlatformCategory.launch, label: 'Launch'),
  ];

  static const Map<PlatformId, PlatformConfig> configs = {
    PlatformId.reddit: PlatformConfig(
      id: PlatformId.reddit,
      apiKey: 'reddit',
      name: 'Reddit',
      category: PlatformCategory.communities,
      brandColor: GrioColors.reddit,
      defaultFormat: 'Discussion Post',
      glyph: 'R',
      rulesSummary:
          '90/10 value-to-promo rule, zero body sales links, raw markdown, authentic vulnerability.',
    ),
    PlatformId.x: PlatformConfig(
      id: PlatformId.x,
      apiKey: 'x',
      name: 'X (Twitter)',
      category: PlatformCategory.micro,
      brandColor: GrioColors.xTwitter,
      defaultFormat: 'Single Tweet / Thread',
      charLimit: 280,
      glyph: 'X',
      rulesSummary:
          '<= 280 chars per tweet, numbered threads (1/N), high idea density, zero intro fluff.',
    ),
    PlatformId.youtube: PlatformConfig(
      id: PlatformId.youtube,
      apiKey: 'youtube',
      name: 'YouTube',
      category: PlatformCategory.video,
      brandColor: GrioColors.youtube,
      defaultFormat: 'Shorts Script (<60s)',
      glyph: 'YT',
      rulesSummary:
          '9-beat retention flow for Shorts or timestamped chapters for Long-Form, spoken audio + visual cues.',
    ),
    PlatformId.tiktok: PlatformConfig(
      id: PlatformId.tiktok,
      apiKey: 'tiktok',
      name: 'TikTok',
      category: PlatformCategory.video,
      brandColor: GrioColors.tiktok,
      defaultFormat: 'Spoken Video Script',
      glyph: 'TT',
      rulesSummary:
          '0-3s pattern interrupt hook, rapid spoken pacing, OST overlays, seamless loop CTA.',
    ),
    PlatformId.instagram: PlatformConfig(
      id: PlatformId.instagram,
      apiKey: 'instagram',
      name: 'Instagram',
      category: PlatformCategory.video,
      brandColor: GrioColors.instagram,
      defaultFormat: 'Reel Script / Carousel',
      charLimit: 2200,
      glyph: 'IG',
      rulesSummary:
          'Reel visual/audio direction or 6-slide carousel blueprint with aesthetic caption.',
    ),
    PlatformId.hackerNews: PlatformConfig(
      id: PlatformId.hackerNews,
      apiKey: 'hacker_news',
      name: 'Hacker News',
      category: PlatformCategory.communities,
      brandColor: GrioColors.hackerNews,
      defaultFormat: 'Show HN / Text Post',
      glyph: 'Y',
      rulesSummary:
          '8-stage flow, neutral factual title, zero marketing hype adjectives, human editorial brief.',
    ),
    PlatformId.indieHackers: PlatformConfig(
      id: PlatformId.indieHackers,
      apiKey: 'indie_hackers',
      name: 'Indie Hackers',
      category: PlatformCategory.communities,
      brandColor: GrioColors.indieHackers,
      defaultFormat: 'Founder Milestone',
      glyph: 'IH',
      rulesSummary:
          'Transparent revenue/metric receipts, failed experiments before wins, peer discussion prompt.',
    ),
    PlatformId.linkedin: PlatformConfig(
      id: PlatformId.linkedin,
      apiKey: 'linkedin',
      name: 'LinkedIn',
      category: PlatformCategory.micro,
      brandColor: GrioColors.linkedin,
      defaultFormat: 'Professional Insight',
      charLimit: 3000,
      glyph: 'in',
      rulesSummary:
          'Canonical THBM method, <= 140 char curiosity hook, Context -> Value -> Payoff, media pairing.',
    ),
    PlatformId.quora: PlatformConfig(
      id: PlatformId.quora,
      apiKey: 'quora',
      name: 'Quora',
      category: PlatformCategory.communities,
      brandColor: GrioColors.quora,
      defaultFormat: 'Authoritative Answer',
      glyph: 'Q',
      rulesSummary:
          'Direct tactical answer in paragraph 1 followed by empirical case-study story.',
    ),
    PlatformId.productHunt: PlatformConfig(
      id: PlatformId.productHunt,
      apiKey: 'product_hunt',
      name: 'Product Hunt',
      category: PlatformCategory.launch,
      brandColor: GrioColors.productHunt,
      defaultFormat: 'Maker Comment & Pitch',
      glyph: 'P',
      rulesSummary:
          'Punchy tagline (<60 chars), problem-solution pitch, authentic Maker first comment.',
    ),
    PlatformId.betalist: PlatformConfig(
      id: PlatformId.betalist,
      apiKey: 'betalist',
      name: 'BetaList',
      category: PlatformCategory.launch,
      brandColor: GrioColors.betalist,
      defaultFormat: 'Early-Access Teaser',
      glyph: 'B',
      rulesSummary:
          'One-sentence value proposition, target early adopter profile, call for beta testers.',
    ),
    PlatformId.medium: PlatformConfig(
      id: PlatformId.medium,
      apiKey: 'medium',
      name: 'Medium',
      category: PlatformCategory.communities,
      brandColor: GrioColors.medium,
      defaultFormat: 'Long-Form Publication',
      glyph: 'M',
      rulesSummary:
          'Multi-act reflective essay with clear markdown subheadings and 11-stage story arc.',
    ),
    PlatformId.threads: PlatformConfig(
      id: PlatformId.threads,
      apiKey: 'threads',
      name: 'Threads',
      category: PlatformCategory.micro,
      brandColor: GrioColors.threads,
      defaultFormat: 'Micro-Blogging Thread',
      charLimit: 500,
      glyph: '@',
      rulesSummary:
          '<= 500 chars per post, conversational cadence, zero hashtag spam, question hook.',
    ),
    PlatformId.facebook: PlatformConfig(
      id: PlatformId.facebook,
      apiKey: 'facebook',
      name: 'Facebook',
      category: PlatformCategory.micro,
      brandColor: GrioColors.facebook,
      defaultFormat: 'Group Discussion',
      glyph: 'f',
      rulesSummary:
          '1-2 sentence mobile-scannable paragraphs, zero body links (first-comment note).',
    ),
  };

  static List<PlatformId> get allPlatformIds => configs.keys.toList();

  static PlatformConfig? configForApiKey(String rawPlatform) {
    final id = PlatformId.fromApiKey(rawPlatform);
    if (id == null) return null;
    return configs[id];
  }
}

class CategoryTabItem {
  const CategoryTabItem({
    required this.id,
    required this.label,
  });

  final PlatformCategory id;
  final String label;
}
