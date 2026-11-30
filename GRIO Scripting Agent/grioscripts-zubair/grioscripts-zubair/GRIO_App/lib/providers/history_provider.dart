import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/errors/app_exception.dart';
import '../core/network/network_status_provider.dart';
import '../models/campaign_model.dart';
import '../models/platform_config.dart';
import 'service_providers.dart';

class HistoryState {
  const HistoryState({
    this.campaigns = const [],
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
    this.selectedPlatformFilter = 'all',
    this.noticeMessage,
    this.deletingId,
  });

  final List<CampaignModel> campaigns;
  final bool isLoading;
  final String? error;
  final String searchQuery;
  final String selectedPlatformFilter;
  final String? noticeMessage;
  final String? deletingId;

  List<String> get availablePlatforms {
    final set = <String>{};
    for (final c in campaigns) {
      for (final card in c.cards) {
        final norm = PlatformId.fromApiKey(card.platform)?.apiKey ??
            card.platform.toLowerCase().replaceAll('-', '_');
        set.add(norm);
      }
    }
    return set.toList();
  }

  HistoryState copyWith({
    List<CampaignModel>? campaigns,
    bool? isLoading,
    String? error,
    bool clearError = false,
    String? searchQuery,
    String? selectedPlatformFilter,
    String? noticeMessage,
    bool clearNotice = false,
    String? deletingId,
    bool clearDeletingId = false,
  }) {
    return HistoryState(
      campaigns: campaigns ?? this.campaigns,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      searchQuery: searchQuery ?? this.searchQuery,
      selectedPlatformFilter:
          selectedPlatformFilter ?? this.selectedPlatformFilter,
      noticeMessage: clearNotice ? null : (noticeMessage ?? this.noticeMessage),
      deletingId: clearDeletingId ? null : (deletingId ?? this.deletingId),
    );
  }
}

class HistoryNotifier extends Notifier<HistoryState> {
  Timer? _noticeTimer;

  @override
  HistoryState build() {
    ref.onDispose(() {
      _noticeTimer?.cancel();
    });
    return const HistoryState();
  }

  Future<void> fetchCampaigns() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final list = await ref.read(campaignRepositoryProvider).fetchAllCampaigns();
      ref.read(networkStatusProvider.notifier).markOnline();
      state = state.copyWith(campaigns: list, isLoading: false);
    } catch (e) {
      if (e is AppException && e.isNetworkError) {
        ref.read(networkStatusProvider.notifier).markOffline();
      }
      state = state.copyWith(
        isLoading: false,
        error: AppException.userFriendly(
          e,
          fallback: 'Could not load campaign archive. Pull down to retry.',
        ),
      );
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setPlatformFilter(String platformKey) {
    final next = state.selectedPlatformFilter == platformKey && platformKey != 'all'
        ? 'all'
        : platformKey;
    state = state.copyWith(selectedPlatformFilter: next);
  }

  void clearFilters() {
    state = state.copyWith(
      searchQuery: '',
      selectedPlatformFilter: 'all',
    );
  }

  List<CampaignModel> get filteredCampaigns {
    return ref.read(campaignRepositoryProvider).filterCampaigns(
          campaigns: state.campaigns,
          searchQuery: state.searchQuery,
          platformFilter: state.selectedPlatformFilter,
        );
  }

  Future<bool> deleteCampaign(String campaignId) async {
    state = state.copyWith(deletingId: campaignId, clearError: true);
    try {
      await ref.read(campaignRepositoryProvider).deleteCampaign(campaignId);
      final updated =
          state.campaigns.where((c) => c.id != campaignId).toList();
      state = state.copyWith(
        campaigns: updated,
        clearDeletingId: true,
        noticeMessage: 'Campaign successfully removed from archive.',
      );
      _noticeTimer?.cancel();
      _noticeTimer = Timer(const Duration(milliseconds: 2500), () {
        state = state.copyWith(clearNotice: true);
      });
      return true;
    } catch (e) {
      state = state.copyWith(
        clearDeletingId: true,
        error: AppException.userFriendly(
          e,
          fallback: 'Unable to delete this campaign right now.',
        ),
      );
      return false;
    }
  }
}

final historyProvider =
    NotifierProvider<HistoryNotifier, HistoryState>(HistoryNotifier.new);
