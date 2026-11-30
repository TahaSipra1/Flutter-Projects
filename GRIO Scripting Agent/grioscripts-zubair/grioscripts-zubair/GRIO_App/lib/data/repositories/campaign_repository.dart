import 'package:dio/dio.dart';
import '../../models/campaign_model.dart';
import '../../models/platform_config.dart';
import '../../models/refine_model.dart';
import '../../services/campaign_service.dart';
import '../../services/content_service.dart';
import '../../services/generation_service.dart';
import '../../services/history_service.dart';

/// Clean Architecture repository abstracting campaigns, SSE streaming,
/// card edits, AI refinements, history filtering, and campaign exports.
abstract class CampaignRepository {
  Future<List<CampaignModel>> fetchAllCampaigns();

  Future<CampaignsPageResult> listCampaigns({
    bool all = true,
    int page = 1,
    int limit = 20,
  });

  Future<CampaignModel> getCampaignById(String campaignId);

  Future<void> deleteCampaign(String campaignId);

  List<CampaignModel> filterCampaigns({
    required List<CampaignModel> campaigns,
    required String searchQuery,
    required String platformFilter,
  });

  Stream<GenerationSseEvent> generateCampaignStream({
    required String topic,
    required String angleStyle,
    required List<PlatformId> platforms,
    required SubOptionsState subOptions,
    String? targetAudience,
    CancelToken? cancelToken,
  });

  Future<CampaignCardModel> saveCardContent({
    required String cardId,
    required String contentEdited,
  });

  Future<RefineResponseModel> refineCard({
    required String cardId,
    required RefineAction action,
    required String currentContent,
    required String platformApiKey,
  });

  Future<String> exportAndShareCampaign({
    required String content,
    required String extension,
  });
}

class CampaignRepositoryImpl implements CampaignRepository {
  CampaignRepositoryImpl(
    this._campaignService,
    this._generationService,
    this._historyService,
    this._contentService,
  );

  final CampaignService _campaignService;
  final GenerationService _generationService;
  final HistoryService _historyService;
  final ContentService _contentService;

  @override
  Future<List<CampaignModel>> fetchAllCampaigns() {
    return _historyService.fetchAllCampaigns();
  }

  @override
  Future<CampaignsPageResult> listCampaigns({
    bool all = true,
    int page = 1,
    int limit = 20,
  }) {
    return _campaignService.listCampaigns(all: all, page: page, limit: limit);
  }

  @override
  Future<CampaignModel> getCampaignById(String campaignId) {
    return _campaignService.getCampaignById(campaignId);
  }

  @override
  Future<void> deleteCampaign(String campaignId) {
    return _historyService.deleteCampaign(campaignId);
  }

  @override
  List<CampaignModel> filterCampaigns({
    required List<CampaignModel> campaigns,
    required String searchQuery,
    required String platformFilter,
  }) {
    return _historyService.filterCampaigns(
      campaigns: campaigns,
      searchQuery: searchQuery,
      platformFilter: platformFilter,
    );
  }

  @override
  Stream<GenerationSseEvent> generateCampaignStream({
    required String topic,
    required String angleStyle,
    required List<PlatformId> platforms,
    required SubOptionsState subOptions,
    String? targetAudience,
    CancelToken? cancelToken,
  }) {
    return _generationService.generateCampaignStream(
      topic: topic,
      angleStyle: angleStyle,
      platforms: platforms,
      subOptions: subOptions,
      targetAudience: targetAudience,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<CampaignCardModel> saveCardContent({
    required String cardId,
    required String contentEdited,
  }) {
    return _contentService.saveCardContent(
      cardId: cardId,
      contentEdited: contentEdited,
    );
  }

  @override
  Future<RefineResponseModel> refineCard({
    required String cardId,
    required RefineAction action,
    required String currentContent,
    required String platformApiKey,
  }) {
    return _contentService.refineCard(
      cardId: cardId,
      action: action,
      currentContent: currentContent,
      platformApiKey: platformApiKey,
    );
  }

  @override
  Future<String> exportAndShareCampaign({
    required String content,
    required String extension,
  }) {
    return _contentService.exportAndShareCampaign(
      content: content,
      extension: extension,
    );
  }
}
