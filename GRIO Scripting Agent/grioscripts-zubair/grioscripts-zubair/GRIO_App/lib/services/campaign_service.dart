import '../core/constants/api_constants.dart';
import '../models/campaign_model.dart';
import 'api_service.dart';

class CampaignsPageResult {
  const CampaignsPageResult({
    required this.campaigns,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  final List<CampaignModel> campaigns;
  final int total;
  final int page;
  final int limit;
  final int totalPages;
}

/// Service wrapping `/api/campaigns` and `/api/campaigns/[id]`.
class CampaignService {
  CampaignService(this._api);

  final ApiService _api;

  Future<CampaignsPageResult> listCampaigns({
    bool all = true,
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _api.get<Map<String, dynamic>>(
      ApiConstants.campaignsPath,
      queryParameters: all ? {'all': 'true'} : {'page': page, 'limit': limit},
    );

    final data = response.data ?? <String, dynamic>{};
    final rawList = data['campaigns'];
    final campaigns = <CampaignModel>[];
    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          campaigns.add(CampaignModel.fromJson(item));
        }
      }
    }

    final meta = data['meta'] is Map<String, dynamic>
        ? data['meta'] as Map<String, dynamic>
        : <String, dynamic>{};

    return CampaignsPageResult(
      campaigns: campaigns,
      total: (meta['total'] is int) ? meta['total'] as int : campaigns.length,
      page: (meta['page'] is int) ? meta['page'] as int : 1,
      limit: (meta['limit'] is int) ? meta['limit'] as int : campaigns.length,
      totalPages: (meta['totalPages'] is int) ? meta['totalPages'] as int : 1,
    );
  }

  Future<CampaignModel> getCampaignById(String campaignId) async {
    final response = await _api.get<Map<String, dynamic>>(
      ApiConstants.campaignByIdPath(campaignId),
    );
    final data = response.data ?? <String, dynamic>{};
    final campaignMap = data['campaign'] is Map<String, dynamic>
        ? data['campaign'] as Map<String, dynamic>
        : data;
    return CampaignModel.fromJson(campaignMap);
  }

  Future<void> deleteCampaign(String campaignId) async {
    await _api.delete<Map<String, dynamic>>(
      ApiConstants.campaignByIdPath(campaignId),
    );
  }
}
