import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/api_constants.dart';
import '../core/constants/platform_constants.dart';
import '../core/errors/app_exception.dart';
import '../core/network/network_status_provider.dart';
import '../core/utils/deterministic_refiner.dart';
import '../core/utils/markdown_compiler.dart';
import '../models/campaign_model.dart';
import '../models/platform_config.dart';
import '../models/refine_model.dart';
import 'service_providers.dart';
import 'settings_provider.dart';

enum StudioConnectionPhase {
  idle,
  checkingConnectivity,
  wakingServer,
  retrying,
  streaming,
  offline,
  failed,
}

class StudioState {
  StudioState({
    this.topic = '',
    this.angleStyle = 'founder_story',
    this.targetAudience = '',
    this.brandVoiceId = 'authentic_founder',
    List<PlatformId>? selectedPlatforms,
    this.subOptions = const SubOptionsState(),
    this.cards = const {},
    this.orderedPlatformIds = const [],
    this.isGenerating = false,
    this.isLoadingCampaign = false,
    this.activeCampaignId,
    this.loadError,
    this.generationError,
    this.connectionPhase = StudioConnectionPhase.idle,
    this.connectionStatusMessage,
    this.noticeMessage,
    this.activeSelectorCategory = PlatformCategory.all,
    this.activeCanvasCategory = PlatformCategory.all,
    this.mobileTabIndex = 0,
  }) : selectedPlatforms =
            selectedPlatforms ?? PlatformConstants.allPlatformIds;

  final String topic;
  final String angleStyle;
  final String targetAudience;
  final String brandVoiceId;
  final List<PlatformId> selectedPlatforms;
  final SubOptionsState subOptions;
  final Map<PlatformId, StudioCardState> cards;
  final List<PlatformId> orderedPlatformIds;
  final bool isGenerating;
  final bool isLoadingCampaign;
  final String? activeCampaignId;
  final String? loadError;
  final String? generationError;
  final StudioConnectionPhase connectionPhase;
  final String? connectionStatusMessage;
  final String? noticeMessage;
  final PlatformCategory activeSelectorCategory;
  final PlatformCategory activeCanvasCategory;
  final int mobileTabIndex; // 0 = Configure, 1 = Canvas

  bool get canGenerate =>
      topic.trim().isNotEmpty && selectedPlatforms.isNotEmpty && !isGenerating;

  int get readyCardsCount => orderedPlatformIds
      .where((id) => cards[id]?.status == CardLifecycleStatus.ready)
      .length;

  int get errorCardsCount => orderedPlatformIds
      .where((id) => cards[id]?.status == CardLifecycleStatus.error)
      .length;

  List<StudioCardState> get readyCards => orderedPlatformIds
      .map((id) => cards[id])
      .whereType<StudioCardState>()
      .where((c) => c.status == CardLifecycleStatus.ready)
      .toList();

  StudioState copyWith({
    String? topic,
    String? angleStyle,
    String? targetAudience,
    String? brandVoiceId,
    List<PlatformId>? selectedPlatforms,
    SubOptionsState? subOptions,
    Map<PlatformId, StudioCardState>? cards,
    List<PlatformId>? orderedPlatformIds,
    bool? isGenerating,
    bool? isLoadingCampaign,
    String? activeCampaignId,
    bool clearActiveCampaignId = false,
    String? loadError,
    bool clearLoadError = false,
    String? generationError,
    bool clearGenerationError = false,
    StudioConnectionPhase? connectionPhase,
    String? connectionStatusMessage,
    bool clearConnectionStatus = false,
    String? noticeMessage,
    bool clearNotice = false,
    PlatformCategory? activeSelectorCategory,
    PlatformCategory? activeCanvasCategory,
    int? mobileTabIndex,
  }) {
    return StudioState(
      topic: topic ?? this.topic,
      angleStyle: angleStyle ?? this.angleStyle,
      targetAudience: targetAudience ?? this.targetAudience,
      brandVoiceId: brandVoiceId ?? this.brandVoiceId,
      selectedPlatforms: selectedPlatforms ?? this.selectedPlatforms,
      subOptions: subOptions ?? this.subOptions,
      cards: cards ?? this.cards,
      orderedPlatformIds: orderedPlatformIds ?? this.orderedPlatformIds,
      isGenerating: isGenerating ?? this.isGenerating,
      isLoadingCampaign: isLoadingCampaign ?? this.isLoadingCampaign,
      activeCampaignId: clearActiveCampaignId
          ? null
          : (activeCampaignId ?? this.activeCampaignId),
      loadError: clearLoadError ? null : (loadError ?? this.loadError),
      generationError: clearGenerationError
          ? null
          : (generationError ?? this.generationError),
      connectionPhase: connectionPhase ?? this.connectionPhase,
      connectionStatusMessage: clearConnectionStatus
          ? null
          : (connectionStatusMessage ?? this.connectionStatusMessage),
      noticeMessage: clearNotice ? null : (noticeMessage ?? this.noticeMessage),
      activeSelectorCategory:
          activeSelectorCategory ?? this.activeSelectorCategory,
      activeCanvasCategory: activeCanvasCategory ?? this.activeCanvasCategory,
      mobileTabIndex: mobileTabIndex ?? this.mobileTabIndex,
    );
  }
}

class StudioNotifier extends Notifier<StudioState> {
  CancelToken? _generationCancelToken;
  final Map<PlatformId, Timer> _debounceTimers = {};
  final Map<PlatformId, Timer> _saveStatusTimers = {};
  final Map<PlatformId, Timer> _feedbackTimers = {};
  final Map<PlatformId, String> _lastSavedContents = {};
  Timer? _noticeTimer;
  bool _isDisposed = false;

  @override
  StudioState build() {
    _isDisposed = false;
    ref.onDispose(() {
      _isDisposed = true;
      _generationCancelToken?.cancel('Studio disposed');
      for (final timer in _debounceTimers.values) {
        timer.cancel();
      }
      for (final timer in _saveStatusTimers.values) {
        timer.cancel();
      }
      for (final timer in _feedbackTimers.values) {
        timer.cancel();
      }
      _noticeTimer?.cancel();
    });
    final settings = ref.read(settingsProvider);
    return StudioState(
      brandVoiceId: settings.brandVoiceId,
      targetAudience: settings.defaultAudience,
    );
  }

  void setTopic(String value) {
    final trimmed = value.length > ApiConstants.topicMaxLength
        ? value.substring(0, ApiConstants.topicMaxLength)
        : value;
    state = state.copyWith(topic: trimmed, clearGenerationError: true);
  }

  void setAngleStyle(String angleId) {
    state = state.copyWith(angleStyle: angleId);
  }

  void setTargetAudience(String value) {
    final trimmed = value.length > ApiConstants.audienceMaxLength
        ? value.substring(0, ApiConstants.audienceMaxLength)
        : value;
    state = state.copyWith(targetAudience: trimmed);
  }

  void setBrandVoice(String voiceId) {
    state = state.copyWith(brandVoiceId: voiceId);
  }

  void setMobileTab(int index) {
    state = state.copyWith(mobileTabIndex: index);
  }

  void setSelectorCategory(PlatformCategory category) {
    state = state.copyWith(activeSelectorCategory: category);
  }

  void setCanvasCategory(PlatformCategory category) {
    state = state.copyWith(activeCanvasCategory: category);
  }

  void togglePlatform(PlatformId id) {
    final current = List<PlatformId>.from(state.selectedPlatforms);
    if (current.contains(id)) {
      current.remove(id);
    } else {
      current.add(id);
    }
    state = state.copyWith(selectedPlatforms: current);
  }

  void selectAllVisible(List<PlatformId> visible) {
    final merged = <PlatformId>{...state.selectedPlatforms, ...visible};
    final ordered = PlatformConstants.allPlatformIds
        .where((id) => merged.contains(id))
        .toList();
    state = state.copyWith(selectedPlatforms: ordered);
  }

  void deselectAllVisible(List<PlatformId> visible) {
    final filtered =
        state.selectedPlatforms.where((id) => !visible.contains(id)).toList();
    state = state.copyWith(selectedPlatforms: filtered);
  }

  void updateSubOptions(SubOptionsState updated) {
    state = state.copyWith(subOptions: updated);
  }

  void clearInputs() {
    state = state.copyWith(
      topic: '',
      targetAudience: '',
      clearGenerationError: true,
    );
  }

  void _showNotice(String message) {
    _noticeTimer?.cancel();
    state = state.copyWith(noticeMessage: message);
    _noticeTimer = Timer(const Duration(milliseconds: 2600), () {
      if (!_isDisposed) {
        state = state.copyWith(clearNotice: true);
      }
    });
  }

  /// Hydrates a campaign from backend `GET /api/campaigns/:id` into Studio.
  Future<void> loadCampaignById(String campaignId) async {
    state = state.copyWith(isLoadingCampaign: true, clearLoadError: true);
    try {
      final campaign = await ref
          .read(campaignRepositoryProvider)
          .getCampaignById(campaignId);
      hydrateCampaignModel(campaign);
    } catch (e) {
      state = state.copyWith(
        isLoadingCampaign: false,
        loadError: AppException.userFriendly(
          e,
          fallback: 'Unable to load campaign right now.',
        ),
      );
    }
  }

  void hydrateCampaignModel(CampaignModel campaign) {
    final loadedCards = <PlatformId, StudioCardState>{};
    final loadedPlatforms = <PlatformId>[];
    _lastSavedContents.clear();

    for (final c in campaign.cards) {
      final platformId = PlatformId.fromApiKey(c.platform);
      if (platformId != null) {
        loadedPlatforms.add(platformId);
        final content = c.effectiveContent;
        _lastSavedContents[platformId] = content;
        loadedCards[platformId] = StudioCardState(
          cardId: c.id,
          platform: platformId,
          formatType: c.formatType.isNotEmpty
              ? c.formatType
              : (PlatformConstants.configs[platformId]?.defaultFormat ??
                  'narrative'),
          content: content,
          auditStatus: c.auditStatus,
          auditLogs: c.auditLogs,
          charCount: c.charCount > 0 ? c.charCount : content.length,
          status: CardLifecycleStatus.ready,
        );
      }
    }

    state = state.copyWith(
      topic: campaign.topic,
      angleStyle: campaign.angleStyle,
      targetAudience: campaign.targetAudience ?? '',
      activeCampaignId: campaign.id,
      selectedPlatforms: loadedPlatforms.isNotEmpty
          ? loadedPlatforms
          : state.selectedPlatforms,
      orderedPlatformIds: loadedPlatforms,
      cards: loadedCards,
      isLoadingCampaign: false,
      clearLoadError: true,
      clearGenerationError: true,
      mobileTabIndex: loadedPlatforms.isNotEmpty ? 1 : 0,
    );
  }

  /// Dispatches real SSE generation to `POST /api/campaigns/generate` with
  /// connectivity check, `/health` cold-start wake-up, and 3 exponential-backoff retries.
  Future<void> generate() async {
    if (!state.canGenerate) return;

    _generationCancelToken?.cancel('Starting new generation');
    final cancelToken = CancelToken();
    _generationCancelToken = cancelToken;

    final chosenPlatforms = List<PlatformId>.from(state.selectedPlatforms);
    final initialCards = <PlatformId, StudioCardState>{};
    for (final p in chosenPlatforms) {
      initialCards[p] = StudioCardState(
        platform: p,
        formatType: PlatformConstants.configs[p]?.defaultFormat ?? 'narrative',
        content: '',
        auditStatus: AuditStatus.passed,
        charCount: 0,
        status: CardLifecycleStatus.skeleton,
      );
    }

    state = state.copyWith(
      isGenerating: true,
      mobileTabIndex: 1,
      orderedPlatformIds: chosenPlatforms,
      cards: initialCards,
      activeCanvasCategory: PlatformCategory.all,
      clearGenerationError: true,
      clearActiveCampaignId: true,
      connectionPhase: StudioConnectionPhase.checkingConnectivity,
      connectionStatusMessage: 'Checking internet connection...',
    );

    final netNotifier = ref.read(networkStatusProvider.notifier);
    if (!await netNotifier.hasDeviceConnectivity()) {
      const offlineMsg =
          'You are offline. Turn on Wi-Fi or mobile data and tap Retry.';
      netNotifier.markOffline(offlineMsg);
      _markRemainingSkeletonsAsError(offlineMsg);
      state = state.copyWith(
        isGenerating: false,
        connectionPhase: StudioConnectionPhase.offline,
        connectionStatusMessage: offlineMsg,
        generationError: offlineMsg,
      );
      return;
    }

    final audienceContext = _buildEffectiveAudience();

    Future<void> runStream() async {
      state = state.copyWith(
        connectionPhase: StudioConnectionPhase.streaming,
        connectionStatusMessage: 'Streaming live platform drafts...',
      );

      final stream = ref.read(campaignRepositoryProvider).generateCampaignStream(
            topic: state.topic,
            angleStyle: state.angleStyle,
            targetAudience: audienceContext,
            platforms: chosenPlatforms,
            subOptions: state.subOptions,
            cancelToken: cancelToken,
          );

      await for (final event in stream) {
        if (event is GenerationInitEvent) {
          state = state.copyWith(activeCampaignId: event.campaignId);
        } else if (event is GenerationCardReadyEvent) {
          final pId = PlatformId.fromApiKey(event.platform);
          if (pId != null) {
            _lastSavedContents[pId] = event.content;
            final nextCards = Map<PlatformId, StudioCardState>.from(state.cards);
            nextCards[pId] = StudioCardState(
              cardId: event.cardId,
              platform: pId,
              formatType: event.formatType,
              content: event.content,
              auditStatus: event.auditStatus,
              auditLogs: event.auditLogs,
              charCount: event.charCount,
              status: CardLifecycleStatus.ready,
            );
            state = state.copyWith(cards: nextCards);
          }
        } else if (event is GenerationCardErrorEvent) {
          final pId = PlatformId.fromApiKey(event.platform);
          if (pId != null) {
            final nextCards = Map<PlatformId, StudioCardState>.from(state.cards);
            nextCards[pId] = StudioCardState(
              platform: pId,
              formatType:
                  PlatformConstants.configs[pId]?.defaultFormat ?? 'narrative',
              content: '',
              auditStatus: AuditStatus.passed,
              charCount: 0,
              status: CardLifecycleStatus.error,
              error: event.error,
            );
            state = state.copyWith(cards: nextCards);
          }
        } else if (event is GenerationCompleteEvent) {
          state = state.copyWith(
            isGenerating: false,
            generationError: event.error,
            connectionPhase: event.error == null
                ? StudioConnectionPhase.idle
                : StudioConnectionPhase.failed,
            clearConnectionStatus: event.error == null,
          );
          if (event.error == null) {
            netNotifier.markOnline();
          }
        }
      }
    }

    const maxAttempts = 3;
    Object? lastError;

    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        await runStream();
        state = state.copyWith(
          isGenerating: false,
          connectionPhase: StudioConnectionPhase.idle,
          clearConnectionStatus: true,
        );
        return;
      } catch (e) {
        lastError = e;
        if (cancelToken.isCancelled ||
            (e is AppException && e.code == 'cancelled')) {
          _markRemainingSkeletonsAsError('Generation cancelled by user.');
          state = state.copyWith(
            isGenerating: false,
            connectionPhase: StudioConnectionPhase.idle,
            clearConnectionStatus: true,
          );
          return;
        }

        // Attempt mid-stream DB recovery if campaign was already created
        final campaignId = state.activeCampaignId;
        if (e is AppException &&
            e.isNetworkError &&
            campaignId != null &&
            campaignId.isNotEmpty) {
          final recovered = await _recoverCampaignAfterDisconnect(campaignId);
          if (recovered) {
            netNotifier.markOnline();
            state = state.copyWith(
              isGenerating: false,
              connectionPhase: StudioConnectionPhase.idle,
              clearConnectionStatus: true,
            );
            return;
          }
        }

        final isRetryable = e is AppException &&
            (e.isNetworkError ||
                e.statusCode == 502 ||
                e.statusCode == 503 ||
                e.statusCode == 504);

        if (!isRetryable || attempt >= maxAttempts) {
          break;
        }

        if (attempt == 1) {
          // Cold-start protection: wake cloud backend via /health first
          netNotifier.markWakingServer();
          state = state.copyWith(
            connectionPhase: StudioConnectionPhase.wakingServer,
            connectionStatusMessage: 'Waking up GRIO cloud server...',
          );
          await ref.read(apiServiceProvider).wakeBackend(
                settleDelay: const Duration(milliseconds: 900),
              );
          // In debug mode, also check local candidate URLs if still using local dev host
          await ref.read(settingsProvider.notifier).ensureReachableBackend();
        } else {
          final delayMs = 800 * (1 << (attempt - 1));
          netNotifier.markRetrying(attempt + 1, maxAttempts);
          state = state.copyWith(
            connectionPhase: StudioConnectionPhase.retrying,
            connectionStatusMessage:
                'Retrying connection (${attempt + 1}/$maxAttempts)...',
          );
          await Future<void>.delayed(Duration(milliseconds: delayMs));
        }

        if (_isDisposed || cancelToken.isCancelled) return;
      }
    }

    // All 3 retries exhausted — surface friendly failure & Retry button
    final errMsg = AppException.userFriendly(
      lastError ?? Exception(),
      fallback: 'Unable to reach GRIO backend after 3 attempts. Tap Retry.',
    );
    if (lastError is AppException && lastError.isNetworkError) {
      netNotifier.markOffline(errMsg);
    }
    _markRemainingSkeletonsAsError(errMsg);
    state = state.copyWith(
      isGenerating: false,
      connectionPhase: StudioConnectionPhase.failed,
      connectionStatusMessage: errMsg,
      generationError: errMsg,
    );
  }

  /// Recovers cards persisted in PostgreSQL if the SSE connection drops mid-stream.
  Future<bool> _recoverCampaignAfterDisconnect(String campaignId) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      await Future<void>.delayed(Duration(seconds: 2 + attempt * 2));
      if (_isDisposed) return false;
      try {
        final campaign = await ref
            .read(campaignRepositoryProvider)
            .getCampaignById(campaignId);
        if (campaign.cards.isNotEmpty) {
          hydrateCampaignModel(campaign);
          if (campaign.status != CampaignStatus.generating) {
            _showNotice('Reconnected and recovered ${campaign.cards.length} cards.');
            return true;
          }
        }
      } catch (_) {
        // Keep trying once more before surfacing error
      }
    }
    return false;
  }

  void cancelGeneration() {
    _generationCancelToken?.cancel('User cancelled generation');
    _markRemainingSkeletonsAsError('Generation cancelled.');
    state = state.copyWith(isGenerating: false);
  }

  void _markRemainingSkeletonsAsError(String message) {
    final nextCards = Map<PlatformId, StudioCardState>.from(state.cards);
    var changed = false;
    for (final entry in nextCards.entries) {
      if (entry.value.status == CardLifecycleStatus.skeleton) {
        nextCards[entry.key] = entry.value.copyWith(
          status: CardLifecycleStatus.error,
          error: message,
        );
        changed = true;
      }
    }
    if (changed) {
      state = state.copyWith(cards: nextCards);
    }
  }

  /// Retries a single failed platform card via `POST /api/campaigns/generate`
  /// with connectivity check, `/health` wake-up, and 3 exponential-backoff retries.
  Future<void> retryPlatform(PlatformId platform) async {
    final current = state.cards[platform];
    if (current == null) return;

    final netNotifier = ref.read(networkStatusProvider.notifier);
    if (!await netNotifier.hasDeviceConnectivity()) {
      const offlineMsg = 'You are offline. Enable Wi-Fi or mobile data and retry.';
      netNotifier.markOffline(offlineMsg);
      final updated = Map<PlatformId, StudioCardState>.from(state.cards);
      updated[platform] = current.copyWith(
        status: CardLifecycleStatus.error,
        error: offlineMsg,
      );
      state = state.copyWith(cards: updated);
      return;
    }

    final nextCards = Map<PlatformId, StudioCardState>.from(state.cards);
    nextCards[platform] = current.copyWith(
      status: CardLifecycleStatus.skeleton,
      clearError: true,
    );
    state = state.copyWith(cards: nextCards);

    const maxAttempts = 3;
    Object? lastError;

    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final stream = ref.read(campaignRepositoryProvider).generateCampaignStream(
              topic: state.topic.trim().isEmpty
                  ? 'Distribution Update'
                  : state.topic.trim(),
              angleStyle: state.angleStyle,
              targetAudience: _buildEffectiveAudience(),
              platforms: [platform],
              subOptions: state.subOptions,
            );

        await for (final event in stream) {
          if (event is GenerationCardReadyEvent) {
            _lastSavedContents[platform] = event.content;
            netNotifier.markOnline();
            final updated = Map<PlatformId, StudioCardState>.from(state.cards);
            updated[platform] = StudioCardState(
              cardId: event.cardId,
              platform: platform,
              formatType: event.formatType,
              content: event.content,
              auditStatus: event.auditStatus,
              auditLogs: event.auditLogs,
              charCount: event.charCount,
              status: CardLifecycleStatus.ready,
            );
            state = state.copyWith(cards: updated);
            return;
          } else if (event is GenerationCardErrorEvent) {
            final updated = Map<PlatformId, StudioCardState>.from(state.cards);
            final existing = updated[platform];
            if (existing != null) {
              updated[platform] = existing.copyWith(
                status: CardLifecycleStatus.error,
                error: event.error,
              );
              state = state.copyWith(cards: updated);
            }
            return;
          }
        }
      } catch (e) {
        lastError = e;
        final isRetryable = e is AppException &&
            (e.isNetworkError ||
                e.statusCode == 502 ||
                e.statusCode == 503 ||
                e.statusCode == 504);
        if (!isRetryable || attempt >= maxAttempts) break;

        if (attempt == 1) {
          await ref.read(apiServiceProvider).wakeBackend(
                settleDelay: const Duration(milliseconds: 900),
              );
        } else {
          await Future<void>.delayed(
            Duration(milliseconds: 700 * (1 << (attempt - 1))),
          );
        }
        if (_isDisposed) return;
      }
    }

    final updated = Map<PlatformId, StudioCardState>.from(state.cards);
    final existing = updated[platform];
    if (existing != null) {
      updated[platform] = existing.copyWith(
        status: CardLifecycleStatus.error,
        error: AppException.userFriendly(
          lastError ?? Exception(),
          fallback: 'Could not regenerate this platform card. Please try again.',
        ),
      );
      state = state.copyWith(cards: updated);
    }
  }

  /// Updates card content locally and schedules debounced `PUT /api/cards/:id`.
  void updateCardContent(PlatformId platform, String newContent) {
    final existing = state.cards[platform];
    if (existing == null) return;

    final updated = Map<PlatformId, StudioCardState>.from(state.cards);
    updated[platform] = existing.copyWith(
      content: newContent,
      charCount: newContent.length,
    );
    state = state.copyWith(cards: updated);

    if (existing.cardId != null && existing.cardId!.isNotEmpty) {
      _debounceTimers[platform]?.cancel();
      _debounceTimers[platform] = Timer(
        const Duration(milliseconds: 1200),
        () => persistCardContent(platform),
      );
    }
  }

  Future<void> persistCardContent(PlatformId platform) async {
    final card = state.cards[platform];
    if (card == null || card.cardId == null || card.cardId!.isEmpty) return;
    if (card.content == _lastSavedContents[platform]) return;

    _setCardSaveStatus(platform, CardSaveStatus.saving);
    try {
      await ref.read(campaignRepositoryProvider).saveCardContent(
            cardId: card.cardId!,
            contentEdited: card.content,
          );
      _lastSavedContents[platform] = card.content;
      _setCardSaveStatus(platform, CardSaveStatus.saved);

      _saveStatusTimers[platform]?.cancel();
      _saveStatusTimers[platform] = Timer(const Duration(seconds: 3), () {
        if (_isDisposed) return;
        if (state.cards[platform]?.saveStatus == CardSaveStatus.saved) {
          _setCardSaveStatus(platform, CardSaveStatus.idle);
        }
      });
    } catch (_) {
      _setCardSaveStatus(platform, CardSaveStatus.error);
    }
  }

  void _setCardSaveStatus(PlatformId platform, CardSaveStatus status) {
    final card = state.cards[platform];
    if (card == null) return;
    final nextCards = Map<PlatformId, StudioCardState>.from(state.cards);
    nextCards[platform] = card.copyWith(saveStatus: status);
    state = state.copyWith(cards: nextCards);
  }

  void _scheduleFeedbackClear(PlatformId platform, {bool clearSaveStatus = false}) {
    _feedbackTimers[platform]?.cancel();
    _feedbackTimers[platform] = Timer(const Duration(milliseconds: 2500), () {
      if (_isDisposed) return;
      final current = state.cards[platform];
      if (current != null) {
        final cleared = Map<PlatformId, StudioCardState>.from(state.cards);
        cleared[platform] = current.copyWith(
          clearFeedback: true,
          saveStatus: clearSaveStatus ? CardSaveStatus.idle : current.saveStatus,
        );
        state = state.copyWith(cards: cleared);
      }
    });
  }

  /// Executes isolated single-card AI refinement via `POST /api/cards/:id/refine`,
  /// falling back to deterministic transform only when offline or cardId is absent.
  Future<void> refineCard(PlatformId platform, RefineAction action) async {
    final card = state.cards[platform];
    if (card == null || card.content.isEmpty || card.isRefining) return;

    final nextCards = Map<PlatformId, StudioCardState>.from(state.cards);
    nextCards[platform] = card.copyWith(
      isRefining: true,
      refiningAction: action.apiValue,
      clearFeedback: true,
    );
    state = state.copyWith(cards: nextCards);

    if (card.cardId != null && card.cardId!.isNotEmpty) {
      try {
        final result = await ref.read(campaignRepositoryProvider).refineCard(
              cardId: card.cardId!,
              action: action,
              currentContent: card.content,
              platformApiKey: platform.apiKey,
            );

        if (result.contentEdited.isNotEmpty) {
          _lastSavedContents[platform] = result.contentEdited;
          final updated = Map<PlatformId, StudioCardState>.from(state.cards);
          final target = updated[platform];
          if (target != null) {
            updated[platform] = target.copyWith(
              content: result.contentEdited,
              charCount: result.contentEdited.length,
              auditStatus: result.auditStatus,
              auditLogs: result.auditLogs,
              isRefining: false,
              clearRefiningAction: true,
              saveStatus: CardSaveStatus.saved,
              lastActionFeedback: action.successFeedback,
            );
            state = state.copyWith(cards: updated);
            _scheduleFeedbackClear(platform, clearSaveStatus: true);
          }
          return;
        }
      } catch (_) {
        // Fall through to deterministic fallback if backend offline
      }
    }

    // Deterministic client-side fallback matching CampaignCard.tsx
    final fallback = DeterministicRefiner.apply(
      action: action,
      content: card.content,
      platform: platform,
    );
    final updated = Map<PlatformId, StudioCardState>.from(state.cards);
    final target = updated[platform];
    if (target != null) {
      updated[platform] = target.copyWith(
        content: fallback.text,
        charCount: fallback.text.length,
        isRefining: false,
        clearRefiningAction: true,
        lastActionFeedback: fallback.feedback,
      );
      state = state.copyWith(cards: updated);
    }

    if (card.cardId != null && card.cardId!.isNotEmpty) {
      unawaited(persistCardContent(platform));
    }

    _scheduleFeedbackClear(platform);
  }

  Future<void> copyAllReadyCards() async {
    final ready = state.readyCards;
    if (ready.isEmpty) return;
    final compiled = MarkdownCompiler.compile(
      topic: state.topic,
      angleStyle: state.angleStyle,
      targetAudience: state.targetAudience,
      readyCards: ready,
    );
    await Clipboard.setData(ClipboardData(text: compiled));
    _showNotice('All ready cards copied to clipboard!');
  }

  Future<void> exportCampaign(String extension) async {
    final ready = state.readyCards;
    if (ready.isEmpty) return;
    final compiled = MarkdownCompiler.compile(
      topic: state.topic,
      angleStyle: state.angleStyle,
      targetAudience: state.targetAudience,
      readyCards: ready,
    );
    try {
      final filename =
          await ref.read(campaignRepositoryProvider).exportAndShareCampaign(
                content: compiled,
                extension: extension,
              );
      _showNotice(
        extension == 'md'
            ? 'Exported Markdown ($filename)'
            : 'Exported Plain Text ($filename)',
      );
    } catch (e) {
      _showNotice(
        AppException.userFriendly(
          e,
          fallback: 'Unable to export campaign file right now.',
        ),
      );
    }
  }

  String? _buildEffectiveAudience() {
    final audience = state.targetAudience.trim();
    final voicePreset = BrandVoicePresets.presets
        .where((p) => p.id == state.brandVoiceId)
        .firstOrNull;
    if (audience.isEmpty && voicePreset == null) return null;
    if (audience.isEmpty) return null;
    if (audience.length <= ApiConstants.audienceMaxLength) {
      return audience;
    }
    return audience.substring(0, ApiConstants.audienceMaxLength);
  }
}

final studioProvider =
    NotifierProvider<StudioNotifier, StudioState>(StudioNotifier.new);
