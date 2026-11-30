import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import '../../models/campaign_model.dart';
import '../constants/api_constants.dart';
import '../errors/app_exception.dart';
import 'dio_client.dart';

/// Parses raw Server-Sent Events (SSE) byte streams from POST /api/campaigns/generate
/// into strongly-typed [GenerationSseEvent] instances.
class SseClient {
  SseClient(this._dioClient);

  final DioClient _dioClient;

  /// Pure SSE block parser exposed for deterministic unit testing.
  static GenerationSseEvent? parseBlock(String block) {
    final normalized = block.replaceAll('\r\n', '\n').trim();
    if (normalized.isEmpty) return null;

    String eventType = '';
    final dataLines = <String>[];

    for (final line in normalized.split('\n')) {
      if (line.startsWith('event:')) {
        eventType = line.substring(6).trim();
      } else if (line.startsWith('data:')) {
        dataLines.add(line.substring(5).trim());
      }
    }

    if (eventType.isEmpty || dataLines.isEmpty) return null;
    final dataStr = dataLines.join('\n');

    final decoded = jsonDecode(dataStr);
    if (decoded is! Map<String, dynamic>) return null;

    switch (eventType) {
      case 'init':
        return GenerationInitEvent(
          campaignId: (decoded['campaignId'] ?? '').toString(),
          expectedCards: (decoded['expectedCards'] is int)
              ? decoded['expectedCards'] as int
              : int.tryParse('${decoded['expectedCards']}') ?? 0,
        );
      case 'card_ready':
        final content = (decoded['content'] ?? '').toString();
        return GenerationCardReadyEvent(
          cardId: (decoded['cardId'] ?? '').toString(),
          platform: (decoded['platform'] ?? '').toString(),
          formatType: (decoded['formatType'] ?? 'narrative').toString(),
          content: content,
          auditStatus: AuditStatus.fromApi(decoded['auditStatus']?.toString()),
          charCount: (decoded['charCount'] is int)
              ? decoded['charCount'] as int
              : content.length,
          auditLogs: decoded['auditLogs']?.toString(),
        );
      case 'card_error':
        return GenerationCardErrorEvent(
          platform: (decoded['platform'] ?? '').toString(),
          error: (decoded['error'] ?? 'Generation failed').toString(),
          retryable: decoded['retryable'] != false,
        );
      case 'complete':
        return GenerationCompleteEvent(
          status: CampaignStatus.fromApi(decoded['status']?.toString()),
          cardsDelivered: (decoded['cardsDelivered'] is int)
              ? decoded['cardsDelivered'] as int
              : int.tryParse('${decoded['cardsDelivered']}') ?? 0,
          error: decoded['error']?.toString(),
        );
      default:
        return null;
    }
  }

  /// Connects to `POST /api/campaigns/generate` and emits real-time SSE events.
  Stream<GenerationSseEvent> streamGeneration({
    required Map<String, dynamic> body,
    CancelToken? cancelToken,
  }) async* {
    try {
      final response = await _dioClient.dio.post<ResponseBody>(
        ApiConstants.campaignsGeneratePath,
        data: body,
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: ApiConstants.generationStreamTimeout,
          headers: const {
            'Accept': 'text/event-stream',
            'Cache-Control': 'no-cache',
          },
        ),
      );

      final stream = response.data?.stream;
      if (stream == null) {
        throw const AppException(
          message: 'The generation stream ended before any response was received. Please try again.',
          code: 'network_error',
        );
      }

      var buffer = '';
      await for (final chunk in utf8.decoder.bind(stream)) {
        buffer += chunk.replaceAll('\r\n', '\n');
        final blocks = buffer.split('\n\n');
        buffer = blocks.removeLast();

        for (final block in blocks) {
          try {
            final parsed = parseBlock(block);
            if (parsed != null) yield parsed;
          } catch (_) {
            // Skip malformed partial frame cleanly
          }
        }
      }

      // Process trailing buffer
      if (buffer.trim().isNotEmpty) {
        try {
          final parsed = parseBlock(buffer);
          if (parsed != null) yield parsed;
        } catch (_) {
          // Ignore incomplete trailing buffer
        }
      }
    } catch (e) {
      throw DioClient.mapError(e);
    }
  }
}
