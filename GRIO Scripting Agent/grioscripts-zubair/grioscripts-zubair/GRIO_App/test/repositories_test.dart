import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grio_app/core/errors/app_exception.dart';
import 'package:grio_app/core/network/network_status_provider.dart';
import 'package:grio_app/data/repositories/campaign_repository.dart';
import 'package:grio_app/models/campaign_model.dart';
import 'package:grio_app/models/platform_config.dart';
import 'package:grio_app/models/refine_model.dart';
import 'package:grio_app/providers/history_provider.dart';
import 'package:grio_app/providers/service_providers.dart';
import 'package:grio_app/services/campaign_service.dart';

class _FakeCampaignRepository implements CampaignRepository {
  List<CampaignModel> campaignsToReturn = [];
  Object? errorToThrow;

  @override
  Future<List<CampaignModel>> fetchAllCampaigns() async {
    if (errorToThrow != null) throw errorToThrow!;
    return campaignsToReturn;
  }

  @override
  Future<CampaignsPageResult> listCampaigns({
    bool all = true,
    int page = 1,
    int limit = 20,
  }) async {
    return CampaignsPageResult(
      campaigns: campaignsToReturn,
      total: campaignsToReturn.length,
      page: page,
      limit: limit,
      totalPages: 1,
    );
  }

  @override
  Future<CampaignModel> getCampaignById(String campaignId) async {
    if (errorToThrow != null) throw errorToThrow!;
    return campaignsToReturn.firstWhere((c) => c.id == campaignId);
  }

  @override
  Future<void> deleteCampaign(String campaignId) async {
    if (errorToThrow != null) throw errorToThrow!;
    campaignsToReturn =
        campaignsToReturn.where((c) => c.id != campaignId).toList();
  }

  @override
  List<CampaignModel> filterCampaigns({
    required List<CampaignModel> campaigns,
    required String searchQuery,
    required String platformFilter,
  }) {
    final q = searchQuery.trim().toLowerCase();
    return campaigns
        .where((c) => q.isEmpty || c.topic.toLowerCase().contains(q))
        .toList();
  }

  @override
  Stream<GenerationSseEvent> generateCampaignStream({
    required String topic,
    required String angleStyle,
    required List<PlatformId> platforms,
    required SubOptionsState subOptions,
    String? targetAudience,
    CancelToken? cancelToken,
  }) =>
      const Stream.empty();

  @override
  Future<CampaignCardModel> saveCardContent({
    required String cardId,
    required String contentEdited,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<RefineResponseModel> refineCard({
    required String cardId,
    required RefineAction action,
    required String currentContent,
    required String platformApiKey,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<String> exportAndShareCampaign({
    required String content,
    required String extension,
  }) async =>
      'grio-campaign.md';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Clean Architecture Repository & Notifier Error Handling', () {
    test('HistoryNotifier maps network error cleanly without leaking internals',
        () async {
      final fakeRepo = _FakeCampaignRepository()
        ..errorToThrow = StateError('SocketException: OS Error host unreachable');

      final container = ProviderContainer(
        overrides: [
          campaignRepositoryProvider.overrideWithValue(fakeRepo),
        ],
      );
      addTearDown(container.dispose);

      await container.read(historyProvider.notifier).fetchCampaigns();
      final state = container.read(historyProvider);

      expect(state.isLoading, isFalse);
      expect(state.campaigns, isEmpty);
      expect(state.error, isNotNull);
      expect(state.error, isNot(contains('SocketException')));
      expect(state.error, contains('Could not load campaign archive'));
    });

    test('HistoryNotifier exposes friendly message for AppException timeout',
        () async {
      final fakeRepo = _FakeCampaignRepository()
        ..errorToThrow = const AppException(
          message: 'timeout',
          code: 'timeout_error',
        );

      final container = ProviderContainer(
        overrides: [
          campaignRepositoryProvider.overrideWithValue(fakeRepo),
        ],
      );
      addTearDown(container.dispose);

      await container.read(historyProvider.notifier).fetchCampaigns();
      final state = container.read(historyProvider);

      expect(state.error, contains('took too long'));
    });

    test('HistoryNotifier loads and deletes campaigns via CampaignRepository',
        () async {
      final sample = CampaignModel(
        id: 'c-100',
        userId: 'u-1',
        topic: 'Launch Day Breakdown',
        angleStyle: 'founder_story',
        status: CampaignStatus.completed,
        cards: const [],
        createdAt: DateTime.utc(2026, 11, 29),
        updatedAt: DateTime.utc(2026, 11, 29),
      );
      final fakeRepo = _FakeCampaignRepository()..campaignsToReturn = [sample];

      final container = ProviderContainer(
        overrides: [
          campaignRepositoryProvider.overrideWithValue(fakeRepo),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(historyProvider.notifier);
      await notifier.fetchCampaigns();
      expect(container.read(historyProvider).campaigns.length, 1);

      final deleted = await notifier.deleteCampaign('c-100');
      expect(deleted, isTrue);
      expect(container.read(historyProvider).campaigns, isEmpty);
      expect(container.read(historyProvider).noticeMessage, isNotNull);
    });

    test('NetworkStatusNotifier tracks offline/online friendly state cleanly',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final netNotifier = container.read(networkStatusProvider.notifier);
      expect(container.read(networkStatusProvider).isOffline, isFalse);

      netNotifier.markOffline();
      final offlineState = container.read(networkStatusProvider);
      expect(offlineState.isOffline, isTrue);
      expect(offlineState.friendlyNotice, isNotNull);

      netNotifier.markOnline();
      expect(container.read(networkStatusProvider).isOffline, isFalse);
      expect(container.read(networkStatusProvider).friendlyNotice, isNull);
    });
  });
}
