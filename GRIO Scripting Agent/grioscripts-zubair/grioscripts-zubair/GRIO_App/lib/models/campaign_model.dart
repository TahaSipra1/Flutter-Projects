import 'platform_config.dart';

enum CampaignStatus {
  generating('GENERATING'),
  completed('COMPLETED'),
  partiallyFailed('PARTIALLY_FAILED'),
  failed('FAILED');

  const CampaignStatus(this.apiValue);
  final String apiValue;

  static CampaignStatus fromApi(String? raw) {
    switch ((raw ?? '').toUpperCase()) {
      case 'GENERATING':
        return CampaignStatus.generating;
      case 'PARTIALLY_FAILED':
        return CampaignStatus.partiallyFailed;
      case 'FAILED':
        return CampaignStatus.failed;
      case 'COMPLETED':
      default:
        return CampaignStatus.completed;
    }
  }
}

enum AuditStatus {
  passed('PASSED'),
  warn('WARN'),
  remediated('REMEDIATED');

  const AuditStatus(this.apiValue);
  final String apiValue;

  static AuditStatus fromApi(String? raw) {
    switch ((raw ?? '').toUpperCase()) {
      case 'WARN':
        return AuditStatus.warn;
      case 'REMEDIATED':
        return AuditStatus.remediated;
      case 'PASSED':
      default:
        return AuditStatus.passed;
    }
  }
}

enum CardLifecycleStatus {
  skeleton,
  ready,
  error,
}

enum CardSaveStatus {
  idle,
  saving,
  saved,
  error,
}

/// Persisted CampaignCard model matching Prisma `CampaignCard`.
class CampaignCardModel {
  const CampaignCardModel({
    required this.id,
    required this.campaignId,
    required this.platform,
    required this.formatType,
    required this.contentRaw,
    required this.contentEdited,
    required this.auditStatus,
    required this.charCount,
    required this.createdAt,
    required this.updatedAt,
    this.subOptions,
    this.auditLogs,
  });

  final String id;
  final String campaignId;
  final String platform;
  final String formatType;
  final Map<String, dynamic>? subOptions;
  final String contentRaw;
  final String contentEdited;
  final AuditStatus auditStatus;
  final String? auditLogs;
  final int charCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get effectiveContent =>
      contentEdited.isNotEmpty ? contentEdited : contentRaw;

  factory CampaignCardModel.fromJson(Map<String, dynamic> json) {
    final raw = (json['contentRaw'] ?? '').toString();
    final edited = (json['contentEdited'] ?? raw).toString();
    return CampaignCardModel(
      id: (json['id'] ?? '').toString(),
      campaignId: (json['campaignId'] ?? '').toString(),
      platform: (json['platform'] ?? '').toString(),
      formatType: (json['formatType'] ?? 'narrative').toString(),
      subOptions: json['subOptions'] is Map<String, dynamic>
          ? json['subOptions'] as Map<String, dynamic>
          : null,
      contentRaw: raw,
      contentEdited: edited,
      auditStatus: AuditStatus.fromApi(json['auditStatus']?.toString()),
      auditLogs: json['auditLogs']?.toString(),
      charCount: (json['charCount'] is int)
          ? json['charCount'] as int
          : edited.length,
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'campaignId': campaignId,
        'platform': platform,
        'formatType': formatType,
        if (subOptions != null) 'subOptions': subOptions,
        'contentRaw': contentRaw,
        'contentEdited': contentEdited,
        'auditStatus': auditStatus.apiValue,
        if (auditLogs != null) 'auditLogs': auditLogs,
        'charCount': charCount,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'updatedAt': updatedAt.toUtc().toIso8601String(),
      };
}

/// Persisted Campaign model matching Prisma `Campaign`.
class CampaignModel {
  const CampaignModel({
    required this.id,
    required this.userId,
    required this.topic,
    required this.angleStyle,
    required this.status,
    required this.cards,
    required this.createdAt,
    required this.updatedAt,
    this.personaId,
    this.targetAudience,
  });

  final String id;
  final String userId;
  final String? personaId;
  final String topic;
  final String? targetAudience;
  final String angleStyle;
  final CampaignStatus status;
  final List<CampaignCardModel> cards;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory CampaignModel.fromJson(Map<String, dynamic> json) {
    final rawCards = json['cards'];
    final parsedCards = <CampaignCardModel>[];
    if (rawCards is List) {
      for (final item in rawCards) {
        if (item is Map<String, dynamic>) {
          parsedCards.add(CampaignCardModel.fromJson(item));
        }
      }
    }
    return CampaignModel(
      id: (json['id'] ?? '').toString(),
      userId: (json['userId'] ?? '').toString(),
      personaId: json['personaId']?.toString(),
      topic: (json['topic'] ?? '').toString(),
      targetAudience: json['targetAudience']?.toString(),
      angleStyle: (json['angleStyle'] ?? 'founder_story').toString(),
      status: CampaignStatus.fromApi(json['status']?.toString()),
      cards: parsedCards,
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        if (personaId != null) 'personaId': personaId,
        'topic': topic,
        if (targetAudience != null) 'targetAudience': targetAudience,
        'angleStyle': angleStyle,
        'status': status.apiValue,
        'cards': cards.map((c) => c.toJson()).toList(),
        'createdAt': createdAt.toUtc().toIso8601String(),
        'updatedAt': updatedAt.toUtc().toIso8601String(),
      };
}

/// Mutable Studio card UI state matching CardState in src/components/studio/types.ts.
class StudioCardState {
  const StudioCardState({
    required this.platform,
    required this.formatType,
    required this.content,
    required this.auditStatus,
    required this.charCount,
    required this.status,
    this.cardId,
    this.auditLogs,
    this.error,
    this.isRefining = false,
    this.refiningAction,
    this.saveStatus = CardSaveStatus.idle,
    this.lastActionFeedback,
  });

  final String? cardId;
  final PlatformId platform;
  final String formatType;
  final String content;
  final AuditStatus auditStatus;
  final String? auditLogs;
  final int charCount;
  final CardLifecycleStatus status;
  final String? error;
  final bool isRefining;
  final String? refiningAction;
  final CardSaveStatus saveStatus;
  final String? lastActionFeedback;

  StudioCardState copyWith({
    String? cardId,
    PlatformId? platform,
    String? formatType,
    String? content,
    AuditStatus? auditStatus,
    String? auditLogs,
    int? charCount,
    CardLifecycleStatus? status,
    String? error,
    bool clearError = false,
    bool? isRefining,
    String? refiningAction,
    bool clearRefiningAction = false,
    CardSaveStatus? saveStatus,
    String? lastActionFeedback,
    bool clearFeedback = false,
  }) {
    return StudioCardState(
      cardId: cardId ?? this.cardId,
      platform: platform ?? this.platform,
      formatType: formatType ?? this.formatType,
      content: content ?? this.content,
      auditStatus: auditStatus ?? this.auditStatus,
      auditLogs: auditLogs ?? this.auditLogs,
      charCount: charCount ?? this.charCount,
      status: status ?? this.status,
      error: clearError ? null : (error ?? this.error),
      isRefining: isRefining ?? this.isRefining,
      refiningAction:
          clearRefiningAction ? null : (refiningAction ?? this.refiningAction),
      saveStatus: saveStatus ?? this.saveStatus,
      lastActionFeedback: clearFeedback
          ? null
          : (lastActionFeedback ?? this.lastActionFeedback),
    );
  }
}

/// SSE Events emitted by POST /api/campaigns/generate
sealed class GenerationSseEvent {
  const GenerationSseEvent();
}

class GenerationInitEvent extends GenerationSseEvent {
  const GenerationInitEvent({
    required this.campaignId,
    required this.expectedCards,
  });

  final String campaignId;
  final int expectedCards;
}

class GenerationCardReadyEvent extends GenerationSseEvent {
  const GenerationCardReadyEvent({
    required this.cardId,
    required this.platform,
    required this.formatType,
    required this.content,
    required this.auditStatus,
    required this.charCount,
    this.auditLogs,
  });

  final String cardId;
  final String platform;
  final String formatType;
  final String content;
  final AuditStatus auditStatus;
  final int charCount;
  final String? auditLogs;
}

class GenerationCardErrorEvent extends GenerationSseEvent {
  const GenerationCardErrorEvent({
    required this.platform,
    required this.error,
    required this.retryable,
  });

  final String platform;
  final String error;
  final bool retryable;
}

class GenerationCompleteEvent extends GenerationSseEvent {
  const GenerationCompleteEvent({
    required this.status,
    required this.cardsDelivered,
    this.error,
  });

  final CampaignStatus status;
  final int cardsDelivered;
  final String? error;
}

DateTime _parseDate(dynamic raw) {
  if (raw is DateTime) return raw;
  if (raw is String) {
    final parsed = DateTime.tryParse(raw);
    if (parsed != null) return parsed;
  }
  return DateTime.now();
}
