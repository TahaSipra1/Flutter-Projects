import 'dart:convert';
import 'dart:io';

/// Standalone Dart verification script that exercises the live production HTTPS
/// GRIO backend `/health` and `POST /api/campaigns/generate` SSE endpoints.
///
/// Run from `GRIO_App/`:
///   dart run tool/verify_production_backend.dart https://grio-backend.vercel.app
Future<void> main(List<String> args) async {
  final baseUrl = (args.isNotEmpty
          ? args.first
          : 'https://grio-backend.vercel.app')
      .trim()
      .replaceAll(RegExp(r'/+$'), '');

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
  try {
    // 1. Verify GET /health
    final healthReq = await client.getUrl(Uri.parse('$baseUrl/health'));
    final healthRes = await healthReq.close();
    final healthBody = await healthRes.transform(utf8.decoder).join();
    if (healthRes.statusCode != 200) {
      stderr.writeln('FAIL: GET /health returned ${healthRes.statusCode}: $healthBody');
      exitCode = 1;
      return;
    }
    stdout.writeln('PASS GET /health (${healthRes.statusCode}): $healthBody');

    // 2. Verify POST /api/campaigns/generate (SSE)
    final genReq = await client.postUrl(
      Uri.parse('$baseUrl/api/campaigns/generate'),
    );
    genReq.headers.contentType = ContentType.json;
    genReq.headers.set('Accept', 'text/event-stream');
    genReq.write(jsonEncode({
      'topic': 'GRIO Dart Production Smoke Check',
      'angleStyle': 'founder_story',
      'platforms': [
        {'platform': 'x'},
      ],
    }));

    final genRes = await genReq.close();
    final sseBody = await genRes.transform(utf8.decoder).join();
    if (genRes.statusCode != 200 ||
        !sseBody.contains('event: init') ||
        !sseBody.contains('event: card_ready') ||
        !sseBody.contains('event: complete')) {
      stderr.writeln(
        'FAIL: POST /api/campaigns/generate (${genRes.statusCode}): $sseBody',
      );
      exitCode = 1;
      return;
    }
    stdout.writeln('PASS POST /api/campaigns/generate (SSE init + card_ready + complete verified)');
  } finally {
    client.close(force: true);
  }
}
