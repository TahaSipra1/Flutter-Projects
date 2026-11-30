import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../core/constants/api_constants.dart';
import '../models/campaign_model.dart';
import '../models/refine_model.dart';
import 'api_service.dart';

/// Handles card content persistence (`PUT /api/cards/:id`),
/// isolated AI refinement (`POST /api/cards/:id/refine`), and file export/sharing.
class ContentService {
  ContentService(this._api);

  final ApiService _api;

  Future<CampaignCardModel> saveCardContent({
    required String cardId,
    required String contentEdited,
  }) async {
    final response = await _api.put<Map<String, dynamic>>(
      ApiConstants.cardByIdPath(cardId),
      data: {'contentEdited': contentEdited},
    );
    return CampaignCardModel.fromJson(response.data ?? <String, dynamic>{});
  }

  Future<RefineResponseModel> refineCard({
    required String cardId,
    required RefineAction action,
    required String currentContent,
    required String platformApiKey,
  }) async {
    final response = await _api.post<Map<String, dynamic>>(
      ApiConstants.cardRefinePath(cardId),
      data: {
        'action': action.apiValue,
        'currentContent': currentContent,
        'platform': platformApiKey,
      },
      options: Options(receiveTimeout: ApiConstants.refineTimeout),
    );
    return RefineResponseModel.fromJson(response.data ?? <String, dynamic>{});
  }

  /// Writes compiled campaign content to a temporary `.md` or `.txt` file and opens the native Android share sheet.
  Future<String> exportAndShareCampaign({
    required String content,
    required String extension, // 'md' or 'txt'
  }) async {
    final dir = await getTemporaryDirectory();
    final filename =
        'grio-campaign-${DateTime.now().millisecondsSinceEpoch}.$extension';
    final file = File('${dir.path}/$filename');
    await file.writeAsString(content);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'GRIO Distribution Campaign',
      ),
    );
    return filename;
  }
}
