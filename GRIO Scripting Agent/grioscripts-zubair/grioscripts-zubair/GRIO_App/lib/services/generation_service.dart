import 'package:dio/dio.dart';
import '../core/network/sse_client.dart';
import '../models/campaign_model.dart';
import '../models/platform_config.dart';

/// Service executing real-time multi-platform SSE generation via POST /api/campaigns/generate.
class GenerationService {
  GenerationService(this._sseClient);

  final SseClient _sseClient;

  Stream<GenerationSseEvent> generateCampaignStream({
    required String topic,
    required String angleStyle,
    required List<PlatformId> platforms,
    required SubOptionsState subOptions,
    String? targetAudience,
    CancelToken? cancelToken,
  }) {
    final platformPayloads = platforms.map((p) {
      final sub = subOptions.buildPayloadFor(p);
      return <String, dynamic>{
        'platform': p.apiKey,
        if (sub != null && sub.isNotEmpty) 'subOptions': sub,
      };
    }).toList();

    final body = <String, dynamic>{
      'topic': topic.trim(),
      'angleStyle': angleStyle,
      if (targetAudience != null && targetAudience.trim().isNotEmpty)
        'targetAudience': targetAudience.trim(),
      'platforms': platformPayloads,
    };

    return _sseClient.streamGeneration(
      body: body,
      cancelToken: cancelToken,
    );
  }
}
