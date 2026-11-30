import '../models/campaign_model.dart';
import '../models/platform_config.dart';
import 'campaign_service.dart';

/// Coordinates campaign history retrieval and client-side search/platform filtering.
class HistoryService {
  HistoryService(this._campaignService);

  final CampaignService _campaignService;

  Future<List<CampaignModel>> fetchAllCampaigns() async {
    final result = await _campaignService.listCampaigns(all: true);
    return result.campaigns;
  }

  Future<void> deleteCampaign(String campaignId) {
    return _campaignService.deleteCampaign(campaignId);
  }

  List<CampaignModel> filterCampaigns({
    required List<CampaignModel> campaigns,
    required String searchQuery,
    required String platformFilter,
  }) {
    final q = searchQuery.trim().toLowerCase();
    final pFilter = platformFilter.trim().toLowerCase().replaceAll('-', '_');

    return campaigns.where((c) {
      final matchesSearch = q.isEmpty ||
          c.topic.toLowerCase().contains(q) ||
          (c.targetAudience?.toLowerCase().contains(q) ?? false);

      final matchesPlatform = pFilter == 'all' ||
          c.cards.any((card) {
            final cardId = PlatformId.fromApiKey(card.platform)?.apiKey ??
                card.platform.toLowerCase().replaceAll('-', '_');
            return cardId == pFilter;
          });

      return matchesSearch && matchesPlatform;
    }).toList();
  }
}
