import '../../models/campaign_model.dart';
import '../constants/platform_constants.dart';

/// Compiles ready campaign cards into Markdown / Plain Text matching CardCanvas.tsx.
class MarkdownCompiler {
  MarkdownCompiler._();

  static String compile({
    required String topic,
    required String angleStyle,
    required String targetAudience,
    required List<StudioCardState> readyCards,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('# GRIO Distribution Campaign');
    buffer.writeln('**Topic:** ${topic.isEmpty ? 'Untitled' : topic}');
    buffer.writeln('**Angle:** $angleStyle');
    if (targetAudience.trim().isNotEmpty) {
      buffer.writeln('**Target Audience:** ${targetAudience.trim()}');
    }
    final now = DateTime.now();
    buffer.writeln(
      '**Generated:** ${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} - ${readyCards.length} Native Platforms Ready',
    );
    buffer.writeln();
    buffer.writeln('---');
    buffer.writeln();

    for (final card in readyCards) {
      final cfg = PlatformConstants.configs[card.platform];
      final name = cfg?.name ?? card.platform.apiKey;
      buffer.writeln('## [$name] - ${card.formatType}');
      buffer.writeln(card.content);
      buffer.writeln();
      buffer.writeln('---');
      buffer.writeln();
    }

    return buffer.toString();
  }
}
