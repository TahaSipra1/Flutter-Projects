import 'package:flutter_test/flutter_test.dart';
import 'package:grio_app/core/config/app_env.dart';
import 'package:grio_app/core/constants/api_constants.dart';
import 'package:grio_app/core/constants/platform_constants.dart';
import 'package:grio_app/core/errors/app_exception.dart';
import 'package:grio_app/models/campaign_model.dart';
import 'package:grio_app/models/platform_config.dart';
import 'package:grio_app/models/refine_model.dart';
import 'package:grio_app/models/user_model.dart';

void main() {
  group('PlatformConstants & PlatformId', () {
    test('contains all 14 platforms with exact configs', () {
      expect(PlatformConstants.allPlatformIds.length, 14);
      expect(PlatformConstants.configs[PlatformId.x]?.charLimit, 280);
      expect(PlatformConstants.configs[PlatformId.threads]?.charLimit, 500);
      expect(PlatformConstants.configs[PlatformId.instagram]?.charLimit, 2200);
      expect(PlatformConstants.configs[PlatformId.linkedin]?.charLimit, 3000);
    });

    test('normalizes backend platform aliases accurately', () {
      expect(PlatformId.fromApiKey('hacker_news'), PlatformId.hackerNews);
      expect(PlatformId.fromApiKey('hacker-news'), PlatformId.hackerNews);
      expect(PlatformId.fromApiKey('hn'), PlatformId.hackerNews);
      expect(PlatformId.fromApiKey('twitter'), PlatformId.x);
      expect(PlatformId.fromApiKey('yt'), PlatformId.youtube);
      expect(PlatformId.fromApiKey('ig'), PlatformId.instagram);
      expect(PlatformId.fromApiKey('ph'), PlatformId.productHunt);
      expect(PlatformId.fromApiKey('indie-hackers'), PlatformId.indieHackers);
    });

    test('builds subOptions payloads for platform generators', () {
      const sub = SubOptionsState(
        redditSubreddit: 'r/startups',
        xIsThread: false,
        youtubeIsShort: false,
        instagramMode: 'carousel',
      );
      expect(sub.buildPayloadFor(PlatformId.reddit), {
        'subreddit': 'r/startups',
        'mode': 'subreddit',
      });
      expect(sub.buildPayloadFor(PlatformId.x), {'isThread': false});
      expect(sub.buildPayloadFor(PlatformId.youtube), {'isShort': false});
      expect(sub.buildPayloadFor(PlatformId.instagram), {'mode': 'carousel'});
      expect(sub.buildPayloadFor(PlatformId.linkedin), isNull);
    });
  });

  group('CampaignModel & RefineResponseModel serialization', () {
    test('parses CampaignModel with nested CampaignCardModel', () {
      final camp = CampaignModel.fromJson({
        'id': 'camp-1',
        'userId': 'dev-user-001',
        'topic': 'Async Concurrency in Python',
        'targetAudience': 'Backend engineers',
        'angleStyle': 'analytical_case_study',
        'status': 'COMPLETED',
        'createdAt': '2026-11-27T10:00:00.000Z',
        'updatedAt': '2026-11-27T10:00:10.000Z',
        'cards': [
          {
            'id': 'card-1',
            'campaignId': 'camp-1',
            'platform': 'hacker_news',
            'formatType': 'show_hn',
            'contentRaw': 'Raw draft',
            'contentEdited': 'Edited draft',
            'auditStatus': 'REMEDIATED',
            'charCount': 12,
            'createdAt': '2026-11-27T10:00:02.000Z',
            'updatedAt': '2026-11-27T10:00:02.000Z',
          }
        ],
      });

      expect(camp.id, 'camp-1');
      expect(camp.status, CampaignStatus.completed);
      expect(camp.cards.length, 1);
      expect(camp.cards.first.auditStatus, AuditStatus.remediated);
      expect(camp.cards.first.effectiveContent, 'Edited draft');
    });

    test('parses RefineResponseModel', () {
      final res = RefineResponseModel.fromJson({
        'success': true,
        'contentEdited': 'Shorter crisp copy.',
        'auditStatus': 'PASSED',
        'auditLogs': '[Deslop] Clean',
      });
      expect(res.success, isTrue);
      expect(res.contentEdited, 'Shorter crisp copy.');
      expect(res.auditStatus, AuditStatus.passed);
      expect(res.auditLogs, '[Deslop] Clean');
    });

    test('GrioUser formats OAuth provider labels', () {
      const googleUser = GrioUser(id: 'u1', name: 'Ada Lovelace', provider: 'google');
      const githubUser = GrioUser(id: 'u2', name: 'Linus Torvalds', provider: 'github');
      expect(googleUser.providerLabel, 'Google OAuth');
      expect(githubUser.providerLabel, 'GitHub OAuth');
      expect(googleUser.initials, 'AL');
    });

    test('ApiConstants.isLocalUrl distinguishes local vs production HTTPS domains', () {
      expect(ApiConstants.isLocalUrl('http://localhost:3004'), isTrue);
      expect(ApiConstants.isLocalUrl('http://127.0.0.1:3004'), isTrue);
      expect(ApiConstants.isLocalUrl('http://10.0.2.2:3004'), isTrue);
      expect(ApiConstants.isLocalUrl('https://grio-backend.vercel.app'), isFalse);
      expect(AppEnv.apiBaseUrl, startsWith('https://'));
      expect(AppEnv.validateBaseUrl('').normalized, AppEnv.apiBaseUrl);
      expect(
        AppEnv.validateBaseUrl('http://localhost:3004', enforceHttps: true)
            .isValid,
        isFalse,
      );
      expect(
        AppEnv.validateBaseUrl('https://grio-backend.vercel.app/', enforceHttps: true)
            .normalized,
        'https://grio-backend.vercel.app',
      );
    });

    test('round-trips toJson and fromJson across CampaignModel, RefineResponseModel, SubOptionsState, and ValidationIssue', () {
      const sub = SubOptionsState(
        redditSubreddit: 'r/SideProject',
        redditMode: 'profile',
        xIsThread: false,
        youtubeIsShort: false,
        instagramMode: 'carousel',
        tiktokIsShort: false,
        threadsIsThread: false,
        indieHackersMode: 'experiment',
        hackerNewsMode: 'standard',
      );
      final subRoundTrip = SubOptionsState.fromJson(sub.toJson());
      expect(subRoundTrip.redditSubreddit, 'r/SideProject');
      expect(subRoundTrip.redditMode, 'profile');
      expect(subRoundTrip.xIsThread, isFalse);
      expect(subRoundTrip.hackerNewsMode, 'standard');

      final camp = CampaignModel(
        id: 'camp-rt',
        userId: 'user-1',
        topic: 'Edge SQLite Sync',
        angleStyle: 'founder_story',
        status: CampaignStatus.completed,
        targetAudience: 'Indie devs',
        createdAt: DateTime.utc(2026, 11, 28, 12),
        updatedAt: DateTime.utc(2026, 11, 28, 12, 5),
        cards: [
          CampaignCardModel(
            id: 'card-rt',
            campaignId: 'camp-rt',
            platform: 'reddit',
            formatType: 'narrative',
            contentRaw: 'Raw copy',
            contentEdited: 'Edited copy',
            auditStatus: AuditStatus.passed,
            charCount: 11,
            createdAt: DateTime.utc(2026, 11, 28, 12, 1),
            updatedAt: DateTime.utc(2026, 11, 28, 12, 2),
          ),
        ],
      );
      final campRoundTrip = CampaignModel.fromJson(camp.toJson());
      expect(campRoundTrip.id, 'camp-rt');
      expect(campRoundTrip.targetAudience, 'Indie devs');
      expect(campRoundTrip.cards.single.contentEdited, 'Edited copy');

      final refine = RefineResponseModel(
        success: true,
        contentEdited: 'Refined draft',
        auditStatus: AuditStatus.remediated,
        auditLogs: 'Trimmed filler',
        card: camp.cards.single,
      );
      final refineRoundTrip = RefineResponseModel.fromJson(refine.toJson());
      expect(refineRoundTrip.contentEdited, 'Refined draft');
      expect(refineRoundTrip.card?.id, 'card-rt');

      const issue = ValidationIssue(
        field: 'topic',
        message: 'Topic is required',
        code: 'too_small',
      );
      final issueRoundTrip = ValidationIssue.fromJson(issue.toJson());
      expect(issueRoundTrip.field, 'topic');
      expect(issueRoundTrip.message, 'Topic is required');
      expect(issueRoundTrip.code, 'too_small');

      const timeout = AppException(
        message: 'SocketException raw details',
        code: 'timeout_error',
      );
      expect(timeout.userFriendlyMessage, contains('took too long'));
      expect(
        AppException.userFriendly(StateError('raw internal')),
        'Something went wrong. Please try again.',
      );
    });
  });
}
