import 'package:flutter_test/flutter_test.dart';
import 'package:grio_app/core/utils/deterministic_refiner.dart';
import 'package:grio_app/core/utils/markdown_compiler.dart';
import 'package:grio_app/models/campaign_model.dart';
import 'package:grio_app/models/platform_config.dart';
import 'package:grio_app/models/refine_model.dart';

void main() {
  group('DeterministicRefiner', () {
    test('deSlop replaces corporate buzzwords', () {
      final result = DeterministicRefiner.deSlop(
        'Let us delve into this game-changer and leverage a holistic approach.',
      );
      expect(result.replacementCount, 4);
      expect(result.deslopped, contains('examine'));
      expect(result.deslopped, contains('major leap'));
      expect(result.deslopped, contains('use'));
      expect(result.deslopped, contains('complete solution'));
    });

    test('punchierHook rewrites opening line', () {
      final res = DeterministicRefiner.apply(
        action: RefineAction.punchierHook,
        content: 'Old opener\nSecond line stays.',
        platform: PlatformId.linkedin,
      );
      expect(res.text, contains('Unpopular opinion'));
      expect(res.text, contains('Second line stays.'));
    });
  });

  group('MarkdownCompiler', () {
    test('compiles ready cards into structured markdown', () {
      final md = MarkdownCompiler.compile(
        topic: 'Zero-Slop Engine',
        angleStyle: 'founder_story',
        targetAudience: 'Indie founders',
        readyCards: const [
          StudioCardState(
            platform: PlatformId.reddit,
            formatType: 'narrative',
            content: 'Reddit post body',
            auditStatus: AuditStatus.passed,
            charCount: 16,
            status: CardLifecycleStatus.ready,
          ),
        ],
      );
      expect(md, contains('# GRIO Distribution Campaign'));
      expect(md, contains('**Topic:** Zero-Slop Engine'));
      expect(md, contains('## [Reddit] - narrative'));
      expect(md, contains('Reddit post body'));
    });
  });
}
