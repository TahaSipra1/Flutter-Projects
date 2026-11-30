import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:grio_app/core/constants/platform_constants.dart';
import 'package:grio_app/core/l10n/grio_localizations.dart';
import 'package:grio_app/core/theme/grio_colors.dart';
import 'package:grio_app/core/theme/grio_theme.dart';
import 'package:grio_app/models/campaign_model.dart';
import 'package:grio_app/models/platform_config.dart';
import 'package:grio_app/screens/authentication/auth_screen.dart';
import 'package:grio_app/screens/dashboard/main_shell.dart';
import 'package:grio_app/screens/studio/studio_screen.dart';
import 'package:grio_app/widgets/campaign_card_widget.dart';
import 'package:grio_app/widgets/platform_chips_grid.dart';

void main() {
  Widget wrapWithTheme(Widget child, {ThemeData? theme}) {
    return ProviderScope(
      child: MaterialApp(
        theme: theme ?? GrioTheme.darkTheme,
        localizationsDelegates: const [
          GrioLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: GrioLocalizations.supportedLocales,
        home: child,
      ),
    );
  }

  testWidgets('AuthScreen renders Google/GitHub OAuth and workspace login',
      (WidgetTester tester) async {
    await tester.pumpWidget(wrapWithTheme(const AuthScreen()));
    expect(find.text('Sign in to GRIO'), findsOneWidget);
    expect(find.text('Continue with Google OAuth'), findsOneWidget);
    expect(find.text('Continue with GitHub OAuth'), findsOneWidget);
    expect(find.text('Continue with Workspace Session'), findsOneWidget);
  });

  testWidgets('PlatformChipsGrid renders all 14 platforms and toggles selection',
      (WidgetTester tester) async {
    var selected = List<PlatformId>.from(PlatformConstants.allPlatformIds);

    await tester.pumpWidget(
      wrapWithTheme(
        Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) {
                return PlatformChipsGrid(
                  selectedPlatforms: selected,
                  activeCategory: PlatformCategory.all,
                  onTogglePlatform: (id) {
                    setState(() {
                      if (selected.contains(id)) {
                        selected.remove(id);
                      } else {
                        selected.add(id);
                      }
                    });
                  },
                  onSelectAllVisible: (ids) => setState(() => selected = ids),
                  onDeselectAllVisible: (_) => setState(() => selected = []),
                );
              },
            ),
          ),
        ),
      ),
    );

    expect(find.text('Reddit'), findsOneWidget);
    expect(find.text('BetaList'), findsOneWidget);
    expect(find.text('Deselect'), findsOneWidget);

    await tester.tap(find.text('Deselect'));
    await tester.pump();
    expect(selected, isEmpty);
    expect(find.text('Select All'), findsOneWidget);
  });

  testWidgets('StudioScreen allows topic input and updates Generate button',
      (WidgetTester tester) async {
    await tester.pumpWidget(wrapWithTheme(const StudioScreen()));
    expect(find.text('Distribution Controls'), findsOneWidget);
    expect(find.text('Generate 14 Platforms'), findsOneWidget);

    await tester.tap(find.textContaining('first 100 paying SaaS customers'));
    await tester.pump();
    expect(
      find.textContaining('How we got our first 100 paying SaaS customers'),
      findsOneWidget,
    );
  });

  testWidgets('CampaignCardWidget renders ready state, copy transition, and error retry',
      (WidgetTester tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    var retried = false;
    await tester.pumpWidget(
      wrapWithTheme(
        Scaffold(
          body: ListView(
            children: [
              const CampaignCardWidget(
                card: StudioCardState(
                  cardId: 'card-1',
                  platform: PlatformId.x,
                  formatType: 'thread',
                  content: '1/2 Lean async runtime.',
                  auditStatus: AuditStatus.passed,
                  charCount: 23,
                  status: CardLifecycleStatus.ready,
                ),
                onUpdateContent: _noopString,
                onRefine: _noopRefine,
              ),
              CampaignCardWidget(
                card: const StudioCardState(
                  platform: PlatformId.youtube,
                  formatType: 'video_script',
                  content: '',
                  auditStatus: AuditStatus.passed,
                  charCount: 0,
                  status: CardLifecycleStatus.error,
                  error: 'Inference timeout',
                ),
                onUpdateContent: _noopString,
                onRefine: _noopRefine,
                onRetry: () => retried = true,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('X (Twitter)'), findsOneWidget);
    expect(find.text('PASSED'), findsOneWidget);
    expect(find.text('Copy Script'), findsOneWidget);

    await tester.ensureVisible(find.text('Copy Script'));
    await tester.pump();
    await tester.tap(find.text('Copy Script'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Copied!'), findsOneWidget);

    // Advance past 2-second copy feedback timer cleanly
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Copy Script'), findsOneWidget);

    await tester.ensureVisible(find.text('Retry Platform'));
    await tester.tap(find.text('Retry Platform'));
    await tester.pump();
    expect(retried, isTrue);
  });

  testWidgets(
      'StudioScreen renders cleanly across phone (360px), tablet (800px), and Windows desktop (1280px) in Light & Dark themes without overflows',
      (WidgetTester tester) async {
    for (final size in const [
      Size(360, 740),
      Size(800, 900),
      Size(1280, 840),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        wrapWithTheme(
          const StudioScreen(),
          theme: size.width >= 1000 ? GrioTheme.lightTheme : GrioTheme.darkTheme,
        ),
      );
      await tester.pump();

      expect(find.text('Distribution Controls'), findsOneWidget);
      if (size.width >= 900) {
        expect(find.text('Studio Canvas Ready'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets(
      'MainShell switches from NavigationBar on phone to NavigationRail on tablet/desktop',
      (WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/a',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => MainShell(navigationShell: shell),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(path: '/a', builder: (_, _) => const SizedBox()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/b', builder: (_, _) => const SizedBox()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/c', builder: (_, _) => const SizedBox()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/d', builder: (_, _) => const SizedBox()),
            ]),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    // Phone layout (390px) -> NavigationBar
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          theme: GrioTheme.darkTheme,
          localizationsDelegates: const [
            GrioLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: GrioLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    // Windows Desktop layout (1280px) -> extended NavigationRail
    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(
      GrioColors.adaptiveBrandColor(Colors.white, Brightness.light),
      GrioColors.textPrimaryLight,
    );

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void _noopString(String _) {}
void _noopRefine(dynamic _) {}
