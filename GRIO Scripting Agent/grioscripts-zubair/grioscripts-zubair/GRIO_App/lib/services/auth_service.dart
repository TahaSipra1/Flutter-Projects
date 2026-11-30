import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/constants/api_constants.dart';
import '../core/errors/app_exception.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

/// Handles user session persistence using FlutterSecureStorage and
/// backend Google/GitHub mobile OAuth flow (`/api/auth/mobile/*`).
class AuthService {
  AuthService(this._storage);

  final FlutterSecureStorage _storage;

  static const String _tokenKey = 'grio_auth_token';
  static const String _userKey = 'grio_auth_user';

  static const GrioUser defaultDevUser = GrioUser(
    id: 'dev-user-001',
    email: 'dev@grio.local',
    name: 'Developer User',
    provider: 'dev',
    isDevSession: true,
  );

  Future<String?> getToken() => _storage.read(key: _tokenKey);

  Future<GrioUser?> getStoredUser() async {
    final raw = await _storage.read(key: _userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return GrioUser.fromJson(decoded);
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  /// Builds the backend URL that initiates Google or GitHub OAuth in the system browser.
  Uri buildOAuthStartUri({
    required String baseUrl,
    required String provider,
  }) {
    final normalizedBase = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.parse('$normalizedBase${ApiConstants.authMobileStartPath}');
    return uri.replace(queryParameters: {
      'provider': provider,
      'redirect_uri': ApiConstants.mobileOAuthRedirectUri,
    });
  }

  /// Parses `grio://auth/callback?...` returned by `/api/auth/mobile/callback`
  /// and persists the Bearer session token + user profile securely.
  Future<GrioUser> completeOAuthCallback(Uri callbackUri) async {
    final params = callbackUri.queryParameters;
    final error = params['error'];
    if (error != null && error.isNotEmpty) {
      final msg = params['message'] ?? 'OAuth sign-in failed ($error).';
      throw AppException(message: msg, code: error);
    }

    final token = params['token'];
    final userId = params['userId'];
    if (token == null || token.isEmpty || userId == null || userId.isEmpty) {
      throw const AppException(
        message: 'OAuth callback did not return a valid session token.',
        code: 'invalid_oauth_callback',
      );
    }

    final user = GrioUser(
      id: userId,
      name: params['name'],
      email: params['email'],
      image: params['image'],
      provider: params['provider'] ?? 'google',
      isDevSession: false,
    );

    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _userKey, value: jsonEncode(user.toJson()));
    return user;
  }

  /// Signs in using the active backend development user session (`src/lib/auth.ts`).
  Future<GrioUser> signInWithDevSession({
    String? customName,
    String? customEmail,
  }) async {
    final user = GrioUser(
      id: defaultDevUser.id,
      name: (customName != null && customName.trim().isNotEmpty)
          ? customName.trim()
          : defaultDevUser.name,
      email: (customEmail != null && customEmail.trim().isNotEmpty)
          ? customEmail.trim()
          : defaultDevUser.email,
      provider: 'dev',
      isDevSession: true,
    );

    await _storage.write(key: _tokenKey, value: 'dev-session-${user.id}');
    await _storage.write(key: _userKey, value: jsonEncode(user.toJson()));
    return user;
  }

  Future<void> signOut({ApiService? apiService}) async {
    if (apiService != null) {
      try {
        await apiService.post<Map<String, dynamic>>(ApiConstants.authLogoutPath);
      } catch (_) {
        // Best-effort backend session invalidation
      }
    }
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
  }
}
