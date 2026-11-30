import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grio_app/app.dart';
import 'package:grio_app/core/config/app_env.dart';
import 'package:grio_app/core/network/dio_client.dart';
import 'package:grio_app/core/network/sse_client.dart';
import 'package:grio_app/models/campaign_model.dart';
import 'package:grio_app/services/api_service.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'Production /health check, real SSE campaign generation, and Studio UI flow succeed',
      (WidgetTester tester) async {
    await AppEnv.load();
    final dioClient = DioClient(baseUrl: AppEnv.apiBaseUrl);
    final apiService = ApiService(dioClient);
    final sseClient = SseClient(dioClient);

    // 1. Live /health check against production HTTPS API
    final health = await apiService.testConnection();
    expect(health.reachable, isTrue, reason: health.message);

    // 2. Real SSE generation against POST /api/campaigns/generate
    final events = await sseClient
        .streamGeneration(
          body: const {
            'topic': 'GRIO Production Integration Smoke Test',
            'angleStyle': 'founder_story',
            'platforms': [
              {'platform': 'x'},
            ],
          },
        )
        .toList();
    expect(events.any((e) => e is GenerationInitEvent), isTrue);
    expect(events.any((e) => e is GenerationCardReadyEvent), isTrue);
    expect(events.any((e) => e is GenerationCompleteEvent), isTrue);

    // 3. Full Flutter UI boot from Splash -> Studio
    await tester.pumpWidget(
      const ProviderScope(
        child: GrioApp(),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('Distribution Controls'), findsOneWidget);
    if (Platform.isAndroid || Platform.isWindows) {
      await tester.tap(find.textContaining('first 100 paying SaaS customers'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('How we got our first 100 paying SaaS customers'),
        findsOneWidget,
      );
    }
  });
}
