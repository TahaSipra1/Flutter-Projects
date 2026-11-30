import 'package:flutter/material.dart';

/// All 14 supported GRIO distribution platforms.
enum PlatformId {
  reddit('reddit'),
  x('x'),
  youtube('youtube'),
  tiktok('tiktok'),
  instagram('instagram'),
  hackerNews('hacker_news'),
  indieHackers('indie_hackers'),
  linkedin('linkedin'),
  quora('quora'),
  productHunt('product_hunt'),
  betalist('betalist'),
  medium('medium'),
  threads('threads'),
  facebook('facebook');

  const PlatformId(this.apiKey);
  final String apiKey;

  static PlatformId? fromApiKey(String raw) {
    final norm = raw.trim().toLowerCase().replaceAll('-', '_');
    switch (norm) {
      case 'reddit':
      case 'subreddits':
        return PlatformId.reddit;
      case 'x':
      case 'twitter':
        return PlatformId.x;
      case 'youtube':
      case 'yt':
        return PlatformId.youtube;
      case 'tiktok':
        return PlatformId.tiktok;
      case 'instagram':
      case 'ig':
        return PlatformId.instagram;
      case 'hacker_news':
      case 'hackernews':
      case 'hn':
        return PlatformId.hackerNews;
      case 'indie_hackers':
      case 'indiehackers':
        return PlatformId.indieHackers;
      case 'linkedin':
        return PlatformId.linkedin;
      case 'quora':
        return PlatformId.quora;
      case 'product_hunt':
      case 'producthunt':
      case 'ph':
        return PlatformId.productHunt;
      case 'betalist':
        return PlatformId.betalist;
      case 'medium':
        return PlatformId.medium;
      case 'threads':
        return PlatformId.threads;
      case 'facebook':
      case 'fb':
        return PlatformId.facebook;
      default:
        return null;
    }
  }
}

enum PlatformCategory {
  all,
  video,
  communities,
  micro,
  launch,
}

class PlatformConfig {
  const PlatformConfig({
    required this.id,
    required this.apiKey,
    required this.name,
    required this.category,
    required this.brandColor,
    required this.defaultFormat,
    required this.glyph,
    required this.rulesSummary,
    this.charLimit,
  });

  final PlatformId id;
  final String apiKey;
  final String name;
  final PlatformCategory category;
  final Color brandColor;
  final String defaultFormat;
  final String glyph;
  final String rulesSummary;
  final int? charLimit;
}

class AngleOption {
  const AngleOption({
    required this.id,
    required this.label,
    required this.description,
  });

  final String id;
  final String label;
  final String description;
}

/// Dynamic contextual sub-options matching page.tsx and Python platform agents.
class SubOptionsState {
  const SubOptionsState({
    this.redditSubreddit = 'r/SaaS',
    this.redditMode = 'subreddit',
    this.xIsThread = true,
    this.youtubeIsShort = true,
    this.instagramMode = 'reel',
    this.tiktokIsShort = true,
    this.threadsIsThread = true,
    this.indieHackersMode = 'milestone',
    this.hackerNewsMode = 'show_hn',
  });

  final String redditSubreddit;
  final String redditMode; // 'subreddit' | 'profile'
  final bool xIsThread;
  final bool youtubeIsShort;
  final String instagramMode; // 'reel' | 'carousel'
  final bool tiktokIsShort;
  final bool threadsIsThread;
  final String indieHackersMode; // 'milestone' | 'experiment' | 'ask_ih'
  final String hackerNewsMode; // 'show_hn' | 'standard'

  SubOptionsState copyWith({
    String? redditSubreddit,
    String? redditMode,
    bool? xIsThread,
    bool? youtubeIsShort,
    String? instagramMode,
    bool? tiktokIsShort,
    bool? threadsIsThread,
    String? indieHackersMode,
    String? hackerNewsMode,
  }) {
    return SubOptionsState(
      redditSubreddit: redditSubreddit ?? this.redditSubreddit,
      redditMode: redditMode ?? this.redditMode,
      xIsThread: xIsThread ?? this.xIsThread,
      youtubeIsShort: youtubeIsShort ?? this.youtubeIsShort,
      instagramMode: instagramMode ?? this.instagramMode,
      tiktokIsShort: tiktokIsShort ?? this.tiktokIsShort,
      threadsIsThread: threadsIsThread ?? this.threadsIsThread,
      indieHackersMode: indieHackersMode ?? this.indieHackersMode,
      hackerNewsMode: hackerNewsMode ?? this.hackerNewsMode,
    );
  }

  Map<String, dynamic>? buildPayloadFor(PlatformId platform) {
    switch (platform) {
      case PlatformId.reddit:
        return {
          'subreddit': redditSubreddit.trim().isEmpty ? 'r/SaaS' : redditSubreddit.trim(),
          'mode': redditMode,
        };
      case PlatformId.x:
        return {'isThread': xIsThread};
      case PlatformId.youtube:
        return {'isShort': youtubeIsShort};
      case PlatformId.instagram:
        return {'mode': instagramMode};
      case PlatformId.tiktok:
        return {'isShort': tiktokIsShort};
      case PlatformId.threads:
        return {'isThread': threadsIsThread};
      case PlatformId.indieHackers:
        return {'mode': indieHackersMode};
      case PlatformId.hackerNews:
        return {'mode': hackerNewsMode};
      default:
        return null;
    }
  }

  factory SubOptionsState.fromJson(Map<String, dynamic> json) {
    return SubOptionsState(
      redditSubreddit: (json['redditSubreddit'] ?? 'r/SaaS').toString(),
      redditMode: (json['redditMode'] ?? 'subreddit').toString(),
      xIsThread: json['xIsThread'] is bool ? json['xIsThread'] as bool : true,
      youtubeIsShort:
          json['youtubeIsShort'] is bool ? json['youtubeIsShort'] as bool : true,
      instagramMode: (json['instagramMode'] ?? 'reel').toString(),
      tiktokIsShort:
          json['tiktokIsShort'] is bool ? json['tiktokIsShort'] as bool : true,
      threadsIsThread: json['threadsIsThread'] is bool
          ? json['threadsIsThread'] as bool
          : true,
      indieHackersMode: (json['indieHackersMode'] ?? 'milestone').toString(),
      hackerNewsMode: (json['hackerNewsMode'] ?? 'show_hn').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'redditSubreddit': redditSubreddit,
        'redditMode': redditMode,
        'xIsThread': xIsThread,
        'youtubeIsShort': youtubeIsShort,
        'instagramMode': instagramMode,
        'tiktokIsShort': tiktokIsShort,
        'threadsIsThread': threadsIsThread,
        'indieHackersMode': indieHackersMode,
        'hackerNewsMode': hackerNewsMode,
      };
}
