import 'package:flutter/foundation.dart';
import '../../models/platform_config.dart';
import '../config/app_env.dart';

/// Public API configuration and endpoint paths matching src/app/api/**.
/// Backend base URL is loaded dynamically from `--dart-define=API_BASE_URL` or `.env`,
/// defaulting to the hosted HTTPS backend (`https://grio-backend.vercel.app`).
class ApiConstants {
  ApiConstants._();

  /// Active default backend base URL resolved from `--dart-define`, `.env`, or hosted HTTPS fallback.
  static String get defaultBaseUrl => AppEnv.apiBaseUrl;

  /// Compile-time constant safe production fallback for initial field defaults.
  static const String productionFallbackUrl = AppEnv.productionFallbackUrl;

  /// Candidate URLs probed ONLY in non-release debug builds when local debugging is used.
  static List<String> get candidateBaseUrls {
    if (kReleaseMode) {
      return [AppEnv.apiBaseUrl];
    }
    return {
      AppEnv.apiBaseUrl,
      'http://localhost:3004',
      'http://10.0.2.2:3004',
    }.toList();
  }

  static bool isLocalUrl(String url) {
    final lower = url.toLowerCase();
    return lower.contains('localhost') ||
        lower.contains('127.0.0.1') ||
        lower.contains('10.0.2.2') ||
        RegExp(r'https?://(192\.168\.|10\.|172\.(1[6-9]|2\d|3[01])\.)')
            .hasMatch(lower);
  }

  static bool get hasProductionBuildUrl => !isLocalUrl(defaultBaseUrl);

  // Actual discovered Next.js Backend Endpoints
  static const String healthPath = '/health';
  static const String apiHealthPath = '/api/health';
  static const String campaignsPath = '/api/campaigns';
  static const String campaignsGeneratePath = '/api/campaigns/generate';
  static String campaignByIdPath(String id) => '/api/campaigns/$id';
  static String cardByIdPath(String id) => '/api/cards/$id';
  static String cardRefinePath(String id) => '/api/cards/$id/refine';

  // Auth Endpoints (Mobile OAuth & Session)
  static const String authSessionPath = '/api/auth/session';
  static const String authMobileStartPath = '/api/auth/mobile/start';
  static const String authLogoutPath = '/api/auth/logout';
  static const String mobileOAuthRedirectUri = 'grio://auth/callback';

  // Validation limits matching Zod schemas in src/app/api/campaigns/generate/route.ts
  static const int topicMaxLength = 2000;
  static const int audienceMaxLength = 250;
  static const int angleMaxLength = 50;

  // Timeouts (15-20s REST timeouts, 75s SSE streaming budget, 25s AI single-card refine)
  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration generationStreamTimeout = Duration(seconds: 75);
  static const Duration refineTimeout = Duration(seconds: 25);
}

/// Angle options matching src/components/studio/types.ts ANGLE_OPTIONS
class AngleOptionsData {
  AngleOptionsData._();

  static const List<AngleOption> options = [
    AngleOption(
      id: 'founder_story',
      label: 'Founder Story / Raw Journey',
      description:
          'Vulnerable, transparent lessons learned building in the trenches',
    ),
    AngleOption(
      id: 'educational_howto',
      label: 'Educational / How-To',
      description: 'Actionable step-by-step framework with concrete takeaways',
    ),
    AngleOption(
      id: 'contrarian_hottake',
      label: 'Contrarian / Hot Take',
      description:
          'Pattern-interrupt perspective challenging conventional industry wisdom',
    ),
    AngleOption(
      id: 'product_launch',
      label: 'Product Launch',
      description: 'High-signal announcement highlighting solved pain points',
    ),
    AngleOption(
      id: 'analytical_case_study',
      label: 'Analytical Case Study',
      description:
          'Data-driven breakdown of teardowns, architecture, or metrics',
    ),
  ];

  static String labelFor(String angleId) {
    for (final opt in options) {
      if (opt.id == angleId) return opt.label;
    }
    return angleId;
  }

  static String shortLabelFor(String angleId) {
    switch (angleId) {
      case 'founder_story':
        return 'Founder Story';
      case 'educational_howto':
        return 'Educational';
      case 'contrarian_hottake':
        return 'Contrarian Hot Take';
      case 'product_launch':
        return 'Product Launch';
      case 'analytical_case_study':
        return 'Case Study';
      default:
        return angleId;
    }
  }

  static String descriptionFor(String angleId) {
    for (final opt in options) {
      if (opt.id == angleId) return opt.description;
    }
    return '';
  }
}

/// Sample ideas matching src/components/studio/StudioControls.tsx SAMPLE_IDEAS
const List<String> kSampleIdeas = [
  'How we got our first 100 paying SaaS customers with \$0 ad spend',
  'Why modern microservices architectures fail 90% of early-stage startups',
  'We open-sourced our core backend engine today - here is what broke',
];

/// Brand Voice presets aligned with SKILLS grio/brand-voice and brand-discovery
class BrandVoicePresets {
  BrandVoicePresets._();

  static const List<BrandVoicePreset> presets = [
    BrandVoicePreset(
      id: 'authentic_founder',
      label: 'Authentic Builder',
      description: 'Candid, transparent metrics, zero corporate fluff',
    ),
    BrandVoicePreset(
      id: 'technical_architect',
      label: 'Systems Architect',
      description: 'Benchmark-driven, trade-offs, engineering depth',
    ),
    BrandVoicePreset(
      id: 'sharp_educator',
      label: 'Sharp Educator',
      description: 'Tactical step-by-step clarity, concrete examples',
    ),
    BrandVoicePreset(
      id: 'contrarian_operator',
      label: 'Contrarian Operator',
      description: 'Challenges industry orthodoxy with field receipts',
    ),
  ];
}

class BrandVoicePreset {
  const BrandVoicePreset({
    required this.id,
    required this.label,
    required this.description,
  });

  final String id;
  final String label;
  final String description;
}
