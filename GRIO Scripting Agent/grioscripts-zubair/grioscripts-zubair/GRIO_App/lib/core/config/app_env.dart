import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Resolves the GRIO HTTPS backend base URL from `--dart-define=API_BASE_URL`
/// (or `--dart-define=GRIO_API_URL`), `.env`, or the hosted HTTPS fallback.
/// Release builds NEVER default to localhost/loopback.
class AppEnv {
  AppEnv._();

  static const String _dartDefineApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static const String _dartDefineLegacyUrl = String.fromEnvironment(
    'GRIO_API_URL',
    defaultValue: '',
  );

  /// Hosted production HTTPS fallback baked into release builds when no override is passed.
  static const String productionFallbackUrl = 'https://grio-backend.vercel.app';
  static const String loopbackFallbackUrl = 'http://localhost:3004';

  static bool _loaded = false;

  /// Loads `.env` if bundled; safe to call multiple times or skip in widget tests.
  static Future<void> load({String fileName = '.env'}) async {
    if (_loaded) return;
    try {
      await dotenv.load(fileName: fileName);
      _loaded = true;
    } catch (_) {
      _loaded = false;
    }
  }

  /// Resolves backend API URL in strict precedence:
  /// 1. `--dart-define=API_BASE_URL=...` (or legacy `GRIO_API_URL`)
  /// 2. `.env` (`API_BASE_URL`, `GRIO_API_URL`, or `BACKEND_URL`)
  /// 3. Hosted HTTPS fallback (`https://grio-backend.vercel.app`)
  static String get apiBaseUrl {
    final definePrimary = _normalize(_dartDefineApiBaseUrl);
    if (definePrimary.isNotEmpty) return definePrimary;

    final defineLegacy = _normalize(_dartDefineLegacyUrl);
    if (defineLegacy.isNotEmpty) return defineLegacy;

    if (_loaded) {
      final envUrl = _normalize(
        dotenv.maybeGet('API_BASE_URL') ??
            dotenv.maybeGet('GRIO_API_URL') ??
            dotenv.maybeGet('BACKEND_URL') ??
            '',
      );
      if (envUrl.isNotEmpty) {
        if (!kReleaseMode || _isHttpsUrl(envUrl)) {
          return envUrl;
        }
      }
    }

    return productionFallbackUrl;
  }

  /// Validates user-supplied URL overrides from Settings.
  /// Empty input resets cleanly to [apiBaseUrl].
  static ({bool isValid, String normalized, String? error}) validateBaseUrl(
    String raw, {
    bool enforceHttps = kReleaseMode,
  }) {
    final trimmed = raw.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.isEmpty) {
      return (isValid: true, normalized: apiBaseUrl, error: null);
    }

    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.host.trim().isEmpty) {
      return (
        isValid: false,
        normalized: trimmed,
        error: 'Enter a valid URL starting with https:// (e.g. $productionFallbackUrl).',
      );
    }

    if (enforceHttps && uri.scheme.toLowerCase() != 'https') {
      return (
        isValid: false,
        normalized: trimmed,
        error: 'Release builds require an HTTPS backend URL (https://...).',
      );
    }

    if (uri.scheme.toLowerCase() != 'https' &&
        uri.scheme.toLowerCase() != 'http') {
      return (
        isValid: false,
        normalized: trimmed,
        error: 'URL scheme must be https:// (or http:// in debug builds).',
      );
    }

    return (isValid: true, normalized: trimmed, error: null);
  }

  static bool _isHttpsUrl(String url) => url.toLowerCase().startsWith('https://');

  static String _normalize(String raw) {
    final trimmed = raw.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.isEmpty) return '';
    final lower = trimmed.toLowerCase();
    if (!lower.startsWith('http://') && !lower.startsWith('https://')) {
      return '';
    }
    return trimmed;
  }
}
