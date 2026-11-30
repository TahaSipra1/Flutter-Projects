import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/errors/app_exception.dart';
import '../models/user_model.dart';
import 'service_providers.dart';
import 'settings_provider.dart';

enum AuthStatus {
  initial,
  unauthenticated,
  authenticated,
}

class AuthState {
  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.isLoading = false,
    this.oauthPendingProvider,
    this.errorMessage,
  });

  final AuthStatus status;
  final GrioUser? user;
  final bool isLoading;
  final String? oauthPendingProvider; // 'google' | 'github'
  final String? errorMessage;

  AuthState copyWith({
    AuthStatus? status,
    GrioUser? user,
    bool clearUser = false,
    bool? isLoading,
    String? oauthPendingProvider,
    bool clearOAuthPending = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      oauthPendingProvider: clearOAuthPending
          ? null
          : (oauthPendingProvider ?? this.oauthPendingProvider),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSub;

  @override
  AuthState build() {
    ref.onDispose(() {
      _linkSub?.cancel();
    });
    return const AuthState();
  }

  Future<void> initialize() async {
    state = state.copyWith(isLoading: true, clearError: true);
    _listenForOAuthDeepLinks();

    final authRepo = ref.read(authRepositoryProvider);
    final token = await authRepo.getToken();
    final storedUser = await authRepo.getStoredUser();

    if (token != null && token.isNotEmpty && storedUser != null) {
      state = AuthState(
        status: AuthStatus.authenticated,
        user: storedUser,
        isLoading: false,
      );
    } else {
      // Match the web app (`src/lib/auth.ts`): enter Studio immediately with
      // the active workspace dev session; OAuth/account switching stays in Profile/Auth.
      final devUser = await authRepo.signInWithDevSession();
      state = AuthState(
        status: AuthStatus.authenticated,
        user: devUser,
        isLoading: false,
      );
    }
  }

  void _listenForOAuthDeepLinks() {
    if (_linkSub != null) return;
    _linkSub = _appLinks.uriLinkStream.listen(
      (uri) {
        if (uri.scheme == 'grio' &&
            uri.host == 'auth' &&
            uri.path.startsWith('/callback')) {
          unawaited(_handleOAuthCallbackUri(uri));
        }
      },
      onError: (_) {},
    );
  }

  Future<void> _handleOAuthCallbackUri(Uri uri) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user =
          await ref.read(authRepositoryProvider).completeOAuthCallback(uri);
      state = AuthState(
        status: AuthStatus.authenticated,
        user: user,
        isLoading: false,
      );
    } catch (e) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        isLoading: false,
        errorMessage: AppException.userFriendly(
          e,
          fallback: 'Sign-in could not be completed. Please try again.',
        ),
      );
    }
  }

  Future<void> startOAuth(String provider) async {
    _listenForOAuthDeepLinks();
    state = state.copyWith(
      isLoading: true,
      oauthPendingProvider: provider,
      clearError: true,
    );

    try {
      final baseUrl = ref.read(settingsProvider).apiBaseUrl;
      final startUri = ref.read(authRepositoryProvider).buildOAuthStartUri(
            baseUrl: baseUrl,
            provider: provider,
          );

      final launched = await launchUrl(
        startUri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        state = state.copyWith(
          isLoading: false,
          clearOAuthPending: true,
          errorMessage:
              'Could not open browser for $provider sign-in. Check your default browser settings.',
        );
      } else {
        // Browser is open; wait for deep link callback while letting user cancel/retry if needed
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        clearOAuthPending: true,
        errorMessage: AppException.userFriendly(
          e,
          fallback: 'Unable to launch sign-in right now. Please try again.',
        ),
      );
    }
  }

  Future<void> signInWithDevSession({
    String? name,
    String? email,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearOAuthPending: true,
      clearError: true,
    );
    try {
      final user = await ref.read(authRepositoryProvider).signInWithDevSession(
            customName: name,
            customEmail: email,
          );
      state = AuthState(
        status: AuthStatus.authenticated,
        user: user,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        isLoading: false,
        errorMessage: AppException.userFriendly(
          e,
          fallback: 'Unable to save workspace session locally.',
        ),
      );
    }
  }

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true);
    await ref.read(authRepositoryProvider).signOut();
    state = const AuthState(
      status: AuthStatus.unauthenticated,
      isLoading: false,
    );
  }
}

final authProvider =
    NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
