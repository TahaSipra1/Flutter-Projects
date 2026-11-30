import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/l10n/grio_localizations.dart';
import 'core/theme/grio_theme.dart';
import 'providers/settings_provider.dart';
import 'routing/app_router.dart';

class GrioApp extends ConsumerWidget {
  const GrioApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final settings = ref.watch(settingsProvider);

    return MaterialApp.router(
      title: 'GRIO',
      debugShowCheckedModeBanner: false,
      theme: GrioTheme.lightTheme,
      darkTheme: GrioTheme.darkTheme,
      themeMode: settings.themeMode,
      localizationsDelegates: const [
        GrioLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: GrioLocalizations.supportedLocales,
      routerConfig: router,
    );
  }
}
