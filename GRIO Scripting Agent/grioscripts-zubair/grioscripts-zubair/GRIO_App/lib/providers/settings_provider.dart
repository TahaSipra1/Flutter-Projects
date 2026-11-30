import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/config/app_env.dart';
import '../core/constants/api_constants.dart';
import 'service_providers.dart';

class SettingsState {
  const SettingsState({
    this.apiBaseUrl = ApiConstants.productionFallbackUrl,
    this.themeMode = ThemeMode.dark,
    this.brandVoiceId = 'authentic_founder',
    this.defaultAudience = '',
    this.isLoaded = false,
  });

  final String apiBaseUrl;
  final ThemeMode themeMode;
  final String brandVoiceId;
  final String defaultAudience;
  final bool isLoaded;

  SettingsState copyWith({
    String? apiBaseUrl,
    ThemeMode? themeMode,
    String? brandVoiceId,
    String? defaultAudience,
    bool? isLoaded,
  }) {
    return SettingsState(
      apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
      themeMode: themeMode ?? this.themeMode,
      brandVoiceId: brandVoiceId ?? this.brandVoiceId,
      defaultAudience: defaultAudience ?? this.defaultAudience,
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }
}

class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() {
    return const SettingsState();
  }

  Future<void> load() async {
    final repo = ref.read(settingsRepositoryProvider);
    final prefs = await repo.loadPreferences();
    final savedUrl = prefs.apiBaseUrl;

    String baseUrl;
    if (savedUrl != null && savedUrl.trim().isNotEmpty) {
      final candidate = savedUrl.trim().replaceAll(RegExp(r'/+$'), '');
      final validation = AppEnv.validateBaseUrl(candidate);
      if (!validation.isValid) {
        baseUrl = ApiConstants.defaultBaseUrl;
        await repo.saveApiBaseUrl(baseUrl);
      } else if ((kReleaseMode || ApiConstants.hasProductionBuildUrl) &&
          ApiConstants.isLocalUrl(candidate)) {
        // Automatically migrate legacy localhost/LAN dev URLs to the production HTTPS URL
        baseUrl = ApiConstants.defaultBaseUrl;
        await repo.saveApiBaseUrl(baseUrl);
      } else {
        baseUrl = validation.normalized;
      }
    } else {
      baseUrl = ApiConstants.defaultBaseUrl;
    }

    repo.applyBaseUrl(baseUrl);

    state = state.copyWith(
      apiBaseUrl: baseUrl,
      themeMode: prefs.themeMode,
      brandVoiceId: prefs.brandVoiceId,
      defaultAudience: prefs.defaultAudience,
      isLoaded: true,
    );
  }

  /// Validates and saves an optional API Base URL override.
  /// Passing an empty string resets cleanly to [ApiConstants.defaultBaseUrl].
  Future<({bool ok, String resolvedUrl, String? error})> updateApiBaseUrl(
    String rawUrl,
  ) async {
    final validation = AppEnv.validateBaseUrl(rawUrl);
    if (!validation.isValid) {
      return (
        ok: false,
        resolvedUrl: state.apiBaseUrl,
        error: validation.error,
      );
    }

    final resolved = validation.normalized;
    final repo = ref.read(settingsRepositoryProvider);
    await repo.saveApiBaseUrl(resolved);
    repo.applyBaseUrl(resolved);
    state = state.copyWith(apiBaseUrl: resolved);
    return (ok: true, resolvedUrl: resolved, error: null);
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    await ref.read(settingsRepositoryProvider).saveThemeMode(mode);
    state = state.copyWith(themeMode: mode);
  }

  Future<void> updateBrandVoice(String voiceId) async {
    await ref.read(settingsRepositoryProvider).saveBrandVoice(voiceId);
    state = state.copyWith(brandVoiceId: voiceId);
  }

  Future<void> updateDefaultAudience(String audience) async {
    final trimmed = audience.trim();
    await ref.read(settingsRepositoryProvider).saveDefaultAudience(trimmed);
    state = state.copyWith(defaultAudience: trimmed);
  }

  Future<void> resetToDefaults() async {
    final defaultUrl = ApiConstants.defaultBaseUrl;
    final repo = ref.read(settingsRepositoryProvider);
    await repo.resetPreferences(defaultUrl);
    repo.applyBaseUrl(defaultUrl);
    state = SettingsState(
      apiBaseUrl: defaultUrl,
      themeMode: ThemeMode.dark,
      brandVoiceId: 'authentic_founder',
      defaultAudience: '',
      isLoaded: true,
    );
  }

  Future<({bool reachable, int? latencyMs, String message})> testConnection() {
    return ref.read(settingsRepositoryProvider).testConnection();
  }

  /// Probes candidate local URLs only in non-release debug mode when current URL is local.
  Future<bool> ensureReachableBackend() async {
    if (kReleaseMode) return false;
    final current = state.apiBaseUrl;
    if (!ApiConstants.isLocalUrl(current)) return false;
    final repo = ref.read(settingsRepositoryProvider);
    if (await repo.isEndpointReachable(current)) return false;

    final detected = await repo.detectReachableBaseUrl(
      candidates: ApiConstants.candidateBaseUrls,
      fallback: current,
    );
    if (detected != current && await repo.isEndpointReachable(detected)) {
      repo.applyBaseUrl(detected);
      state = state.copyWith(apiBaseUrl: detected);
      return true;
    }
    return false;
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, SettingsState>(SettingsNotifier.new);
