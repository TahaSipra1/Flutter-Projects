import '../../models/platform_config.dart';
import '../../models/refine_model.dart';

/// Deterministic client-side refinement fallback matching CampaignCard.tsx
/// (used ONLY when cardId is missing or backend refine endpoint is offline).
class DeterministicRefiner {
  DeterministicRefiner._();

  static ({String text, String feedback}) apply({
    required RefineAction action,
    required String content,
    required PlatformId platform,
  }) {
    switch (action) {
      case RefineAction.punchierHook:
        return (
          text: _punchierHook(content, platform),
          feedback: 'Hook sharpened!',
        );
      case RefineAction.shorter:
        return (
          text: _shorter(content),
          feedback: 'Condensed ~30%!',
        );
      case RefineAction.casual:
        return (
          text: _casual(content),
          feedback: 'Shifted to casual tone!',
        );
      case RefineAction.regenerate:
        return (
          text: _casual(content),
          feedback: 'Refreshed locally (offline fallback)',
        );
      case RefineAction.deslop:
        final res = deSlop(content);
        return (
          text: res.deslopped,
          feedback: res.replacementCount > 0
              ? 'Scrubbed ${res.replacementCount} clichés!'
              : 'Zero slop detected!',
        );
    }
  }

  static String _punchierHook(String content, PlatformId platform) {
    final lines = content.split('\n');
    final String newHook;
    switch (platform) {
      case PlatformId.x:
      case PlatformId.threads:
        newHook =
            "I spent 12 months making this mistake so you don't have to waste time:";
        break;
      case PlatformId.reddit:
      case PlatformId.hackerNews:
      case PlatformId.indieHackers:
        newHook =
            'Nobody talks about this publicly, but here is what actually happens behind the scenes:';
        break;
      case PlatformId.youtube:
      case PlatformId.tiktok:
        newHook =
            '[HOOK | 0:00]: If you are still doing this, you are leaving 80% of your growth on the table.';
        break;
      case PlatformId.linkedin:
        newHook =
            'Unpopular opinion after analyzing 100+ production systems:';
        break;
      default:
        newHook =
            'Here is the critical lesson most teams discover way too late:';
    }

    if (lines.isNotEmpty && lines.first.trim().isNotEmpty) {
      lines[0] = newHook;
      return lines.join('\n');
    }
    return '$newHook\n\n$content';
  }

  static String _shorter(String content) {
    final paragraphs =
        content.split('\n\n').where((p) => p.trim().isNotEmpty).toList();
    if (paragraphs.length <= 1) {
      final words = content.split(' ');
      final cut = (words.length * 0.7).floor().clamp(10, words.length);
      return '${words.take(cut).join(' ')}...';
    }
    return [
      paragraphs.first,
      paragraphs[paragraphs.length ~/ 2],
      paragraphs.last,
    ].join('\n\n');
  }

  static String _casual(String content) {
    var result = content;
    final replacements = <(RegExp, String)>[
      (RegExp(r'\bIn conclusion\b', caseSensitive: false), 'Bottom line'),
      (RegExp(r'\bAdditionally\b', caseSensitive: false), 'Also'),
      (RegExp(r'\bFurthermore\b', caseSensitive: false), 'Plus'),
      (RegExp(r'\bHowever\b', caseSensitive: false), 'But'),
      (RegExp(r'\bWe discovered that\b', caseSensitive: false), 'Turns out,'),
      (RegExp(r'\bOur team realized\b', caseSensitive: false), 'We noticed'),
    ];
    for (final (pattern, replacement) in replacements) {
      result = result.replaceAll(pattern, replacement);
    }
    return result;
  }

  static ({String deslopped, int replacementCount}) deSlop(String content) {
    final slopDictionary = <(RegExp, String)>[
      (RegExp(r'\bdelve into\b', caseSensitive: false), 'examine'),
      (RegExp(r'\bgame-changer\b', caseSensitive: false), 'major leap'),
      (RegExp(r'\btestament to\b', caseSensitive: false), 'proof of'),
      (RegExp(r'\btapestry of\b', caseSensitive: false), 'mix of'),
      (
        RegExp(r"\bin today['’]s fast-paced world\b", caseSensitive: false),
        'today'
      ),
      (RegExp(r'\bleverage\b', caseSensitive: false), 'use'),
      (RegExp(r'\bseamlessly\b', caseSensitive: false), 'smoothly'),
      (RegExp(r'\bunleash\b', caseSensitive: false), 'release'),
      (RegExp(r'\bsupercharge\b', caseSensitive: false), 'accelerate'),
      (RegExp(r'\brevolutionary\b', caseSensitive: false), 'effective'),
      (RegExp(r'\bfurthermore\b', caseSensitive: false), 'also'),
      (
        RegExp(r'\bit is important to note that\b', caseSensitive: false),
        'note that'
      ),
      (
        RegExp(r'\bholistic approach\b', caseSensitive: false),
        'complete solution'
      ),
      (
        RegExp(r'\bparadigm shift\b', caseSensitive: false),
        'fundamental change'
      ),
    ];

    var deslopped = content;
    var replacementCount = 0;
    for (final (pattern, replacement) in slopDictionary) {
      if (pattern.hasMatch(deslopped)) {
        deslopped = deslopped.replaceAll(pattern, replacement);
        replacementCount++;
      }
    }
    return (deslopped: deslopped, replacementCount: replacementCount);
  }
}
