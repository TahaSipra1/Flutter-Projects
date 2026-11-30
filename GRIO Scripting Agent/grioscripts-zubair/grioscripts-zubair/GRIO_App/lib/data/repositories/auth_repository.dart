import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';

/// Clean Architecture data boundary for authentication & session persistence.
abstract class AuthRepository {
  Future<String?> getToken();
  Future<GrioUser?> getStoredUser();
  Uri buildOAuthStartUri({
    required String baseUrl,
    required String provider,
  });
  Future<GrioUser> completeOAuthCallback(Uri callbackUri);
  Future<GrioUser> signInWithDevSession({
    String? customName,
    String? customEmail,
  });
  Future<void> signOut();
}

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._authService, this._apiService);

  final AuthService _authService;
  final ApiService _apiService;

  @override
  Future<String?> getToken() => _authService.getToken();

  @override
  Future<GrioUser?> getStoredUser() => _authService.getStoredUser();

  @override
  Uri buildOAuthStartUri({
    required String baseUrl,
    required String provider,
  }) {
    return _authService.buildOAuthStartUri(
      baseUrl: baseUrl,
      provider: provider,
    );
  }

  @override
  Future<GrioUser> completeOAuthCallback(Uri callbackUri) {
    return _authService.completeOAuthCallback(callbackUri);
  }

  @override
  Future<GrioUser> signInWithDevSession({
    String? customName,
    String? customEmail,
  }) {
    return _authService.signInWithDevSession(
      customName: customName,
      customEmail: customEmail,
    );
  }

  @override
  Future<void> signOut() {
    return _authService.signOut(apiService: _apiService);
  }
}
