import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../../core/constants/api_constants.dart';
import '../../services/api_service.dart';

class StoredSettings {
  const StoredSettings({
    this.apiBaseUrl,
    this.themeMode = ThemeMode.dark,
    this.brandVoiceId = 'authentic_founder',
    this.defaultAudience = '',
  });

  final String? apiBaseUrl;
  final ThemeMode themeMode;
  final String brandVoiceId;
  final String defaultAudience;
}

/// Clean Architecture data boundary for persistent app preferences and
/// backend health / URL reachability checks.
abstract class SettingsRepository {
  Future<StoredSettings> loadPreferences();
  Future<void> saveApiBaseUrl(String baseUrl);
  Future<void> saveThemeMode(ThemeMode mode);
  Future<void> saveBrandVoice(String voiceId);
  Future<void> saveDefaultAudience(String audience);
  Future<void> resetPreferences(String defaultBaseUrl);
  void applyBaseUrl(String baseUrl);
  Future<({bool reachable, int? latencyMs, String message})> testConnection();
  Future<bool> isEndpointReachable(String baseUrl);
  Future<String> detectReachableBaseUrl({
    required List<String> candidates,
    required String fallback,
  });
}

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(
    this._storage,
    this._apiService, {
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  final FlutterSecureStorage _storage;
  final ApiService _apiService;
  final http.Client _httpClient;

  static const _keyBaseUrl = 'grio_api_base_url';
  static const _keyThemeMode = 'grio_theme_mode';
  static const _keyBrandVoice = 'grio_brand_voice';
  static const _keyDefaultAudience = 'grio_default_audience';

  @override
  Future<StoredSettings> loadPreferences() async {
    final savedUrl = await _storage.read(key: _keyBaseUrl);
    final savedTheme = await _storage.read(key: _keyThemeMode);
    final savedVoice = await _storage.read(key: _keyBrandVoice);
    final savedAudience = await _storage.read(key: _keyDefaultAudience);

    return StoredSettings(
      apiBaseUrl: savedUrl,
      themeMode: savedTheme == 'light' ? ThemeMode.light : ThemeMode.dark,
      brandVoiceId: (savedVoice != null && savedVoice.isNotEmpty)
          ? savedVoice
          : 'authentic_founder',
      defaultAudience: savedAudience ?? '',
    );
  }

  @override
  Future<void> saveApiBaseUrl(String baseUrl) {
    return _storage.write(key: _keyBaseUrl, value: baseUrl);
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) {
    return _storage.write(
      key: _keyThemeMode,
      value: mode == ThemeMode.light ? 'light' : 'dark',
    );
  }

  @override
  Future<void> saveBrandVoice(String voiceId) {
    return _storage.write(key: _keyBrandVoice, value: voiceId);
  }

  @override
  Future<void> saveDefaultAudience(String audience) {
    return _storage.write(key: _keyDefaultAudience, value: audience);
  }

  @override
  Future<void> resetPreferences(String defaultBaseUrl) async {
    await _storage.write(key: _keyBaseUrl, value: defaultBaseUrl);
    await _storage.write(key: _keyThemeMode, value: 'dark');
    await _storage.write(key: _keyBrandVoice, value: 'authentic_founder');
    await _storage.write(key: _keyDefaultAudience, value: '');
  }

  @override
  void applyBaseUrl(String baseUrl) {
    _apiService.setBaseUrl(baseUrl);
  }

  @override
  Future<({bool reachable, int? latencyMs, String message})> testConnection() {
    return _apiService.testConnection();
  }

  @override
  Future<bool> isEndpointReachable(String baseUrl) async {
    final normalized = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (normalized.isEmpty) return false;
    final uri = Uri.tryParse(
      '$normalized${ApiConstants.campaignsPath}?limit=1',
    );
    if (uri == null || !uri.hasScheme) return false;
    try {
      final res = await _httpClient
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(milliseconds: 2500));
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<String> detectReachableBaseUrl({
    required List<String> candidates,
    required String fallback,
  }) async {
    final results = await Future.wait(
      candidates.map((candidate) async {
        final ok = await isEndpointReachable(candidate);
        return ok ? candidate : null;
      }),
    );
    for (final match in results) {
      if (match != null) return match;
    }
    return fallback;
  }
}
