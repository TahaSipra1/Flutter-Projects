import 'package:flutter_test/flutter_test.dart';
import 'package:grio_app/core/network/sse_client.dart';
import 'package:grio_app/models/campaign_model.dart';

void main() {
  group('SseClient.parseBlock', () {
    test('parses init event', () {
      final evt = SseClient.parseBlock(
        'event: init\ndata: {"campaignId":"c-123","expectedCards":14}',
      );
      expect(evt, isA<GenerationInitEvent>());
      final init = evt as GenerationInitEvent;
      expect(init.campaignId, 'c-123');
      expect(init.expectedCards, 14);
    });

    test('parses card_ready event', () {
      final evt = SseClient.parseBlock(
        'event: card_ready\ndata: {"cardId":"k-1","platform":"reddit","formatType":"narrative","content":"Hello r/SaaS","auditStatus":"PASSED","charCount":12}',
      );
      expect(evt, isA<GenerationCardReadyEvent>());
      final card = evt as GenerationCardReadyEvent;
      expect(card.cardId, 'k-1');
      expect(card.platform, 'reddit');
      expect(card.content, 'Hello r/SaaS');
      expect(card.auditStatus, AuditStatus.passed);
      expect(card.charCount, 12);
    });

    test('parses card_error event', () {
      final evt = SseClient.parseBlock(
        'event: card_error\ndata: {"platform":"youtube","error":"Timeout","retryable":true}',
      );
      expect(evt, isA<GenerationCardErrorEvent>());
      final err = evt as GenerationCardErrorEvent;
      expect(err.platform, 'youtube');
      expect(err.error, 'Timeout');
      expect(err.retryable, isTrue);
    });

    test('parses complete event', () {
      final evt = SseClient.parseBlock(
        'event: complete\ndata: {"status":"PARTIALLY_FAILED","cardsDelivered":13}',
      );
      expect(evt, isA<GenerationCompleteEvent>());
      final complete = evt as GenerationCompleteEvent;
      expect(complete.status, CampaignStatus.partiallyFailed);
      expect(complete.cardsDelivered, 13);
    });
  });
}
