import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/platform_config.dart';
import '../providers/auth_provider.dart';
import '../screens/authentication/auth_screen.dart';
import '../screens/content/card_detail_editor_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/dashboard/main_shell.dart';
import '../screens/history/campaign_details_screen.dart';
import '../screens/history/history_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/studio/studio_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String auth = '/auth';
  static const String dashboard = '/dashboard';
  static const String studio = '/studio';
  static const String history = '/history';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String campaignDetails = '/campaign/:id';
  static const String cardEditor = '/card/:platform';

  static String campaignDetailsPath(String id) => '/campaign/$id';
  static String cardEditorPath(PlatformId platform) => '/card/${platform.apiKey}';
}

/// Bridges Riverpod auth state changes to GoRouter refreshListenable.
class _AuthRouterRefresh extends ChangeNotifier {
  _AuthRouterRefresh(this.ref) {
    ref.listen<AuthState>(authProvider, (_, _) {
      notifyListeners();
    });
  }
  final Ref ref;
}

CustomTransitionPage<void> _fadeSlidePage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshListenable = _AuthRouterRefresh(ref);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final loc = state.matchedLocation;

      if (authState.status == AuthStatus.initial) {
        return loc == AppRoutes.splash ? null : AppRoutes.splash;
      }

      if (authState.status == AuthStatus.unauthenticated) {
        if (loc == AppRoutes.auth || loc == AppRoutes.settings) return null;
        return AppRoutes.auth;
      }

      if (authState.status == AuthStatus.authenticated &&
          (loc == AppRoutes.splash || loc == AppRoutes.auth)) {
        return AppRoutes.studio;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => _fadeSlidePage(
          state: state,
          child: const SplashScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.auth,
        pageBuilder: (context, state) => _fadeSlidePage(
          state: state,
          child: const AuthScreen(),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.studio,
                builder: (context, state) {
                  final campaignId = state.uri.queryParameters['campaignId'];
                  return StudioScreen(initialCampaignId: campaignId);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.history,
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.campaignDetails,
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return _fadeSlidePage(
            state: state,
            child: CampaignDetailsScreen(campaignId: id),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.cardEditor,
        pageBuilder: (context, state) {
          final rawPlatform = state.pathParameters['platform'] ?? 'reddit';
          final platformId =
              PlatformId.fromApiKey(rawPlatform) ?? PlatformId.reddit;
          return _fadeSlidePage(
            state: state,
            child: CardDetailEditorScreen(platform: platformId),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.settings,
        pageBuilder: (context, state) => _fadeSlidePage(
          state: state,
          child: const SettingsScreen(),
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.explore_off_rounded, size: 42),
              const SizedBox(height: 12),
              const Text(
                'Page not found',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context.go(AppRoutes.studio),
                child: const Text('Return to Studio'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
});
