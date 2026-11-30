import 'campaign_model.dart';

/// All 5 AI card refinement actions supported by POST /api/cards/[id]/refine.
enum RefineAction {
  punchierHook('punchier_hook', 'Punchier Hook', 'Hook sharpened with AI!'),
  shorter('shorter', 'Make Shorter', 'Condensed with AI!'),
  casual('casual', 'Casual Tone', 'Shifted to casual tone with AI!'),
  regenerate('regenerate', 'Regenerate', 'Regenerated fresh draft with AI!'),
  deslop('deslop', 'De-Slop', 'Scrubbed clichés with AI!');

  const RefineAction(this.apiValue, this.label, this.successFeedback);
  final String apiValue;
  final String label;
  final String successFeedback;
}

class RefineResponseModel {
  const RefineResponseModel({
    required this.success,
    required this.contentEdited,
    required this.auditStatus,
    this.auditLogs,
    this.card,
  });

  final bool success;
  final String contentEdited;
  final AuditStatus auditStatus;
  final String? auditLogs;
  final CampaignCardModel? card;

  factory RefineResponseModel.fromJson(Map<String, dynamic> json) {
    final cardJson = json['card'];
    final parsedCard = cardJson is Map<String, dynamic>
        ? CampaignCardModel.fromJson(cardJson)
        : null;
    final edited = (json['contentEdited'] ?? parsedCard?.contentEdited ?? '').toString();
    return RefineResponseModel(
      success: json['success'] != false,
      contentEdited: edited,
      auditStatus: AuditStatus.fromApi(
        json['auditStatus']?.toString() ?? parsedCard?.auditStatus.apiValue,
      ),
      auditLogs: json['auditLogs']?.toString() ?? parsedCard?.auditLogs,
      card: parsedCard,
    );
  }

  Map<String, dynamic> toJson() => {
        'success': success,
        'contentEdited': contentEdited,
        'auditStatus': auditStatus.apiValue,
        if (auditLogs != null) 'auditLogs': auditLogs,
        if (card != null) 'card': card!.toJson(),
      };
}
