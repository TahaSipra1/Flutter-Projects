import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// App-level localization strings supporting English (`en`) and Spanish (`es`),
/// paired with `flutter_localizations` delegates for Material/Cupertino widgets.
class GrioLocalizations {
  GrioLocalizations(this.locale);

  final Locale locale;

  static const LocalizationsDelegate<GrioLocalizations> delegate =
      _GrioLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('es'),
  ];

  static GrioLocalizations of(BuildContext context) {
    return Localizations.of<GrioLocalizations>(context, GrioLocalizations) ??
        GrioLocalizations(const Locale('en'));
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'appTitle': 'GRIO',
      'engineTagline': 'Platform-Native Anti-Slop Engine',
      'navDashboard': 'Dashboard',
      'navStudio': 'Studio',
      'navHistory': 'History',
      'navProfile': 'Profile',
      'dashboardSubtitle': 'DASHBOARD',
      'studioSubtitle': 'v1.0 STUDIO',
      'historySubtitle': 'v1.0 HISTORY',
      'profileSubtitle': 'PROFILE',
      'settingsTitle': 'Settings & Backend',
      'openAiStudio': 'Open AI Studio',
      'library': 'Library',
      'quickLaunchIdeas': 'QUICK LAUNCH IDEAS',
      'recentCampaigns': 'RECENT CAMPAIGNS',
      'viewAll': 'View All',
      'configure': 'Configure',
      'retry': 'Retry',
    },
    'es': {
      'appTitle': 'GRIO',
      'engineTagline': 'Motor Nativo Anti-Slop',
      'navDashboard': 'Panel',
      'navStudio': 'Estudio',
      'navHistory': 'Historial',
      'navProfile': 'Perfil',
      'dashboardSubtitle': 'PANEL',
      'studioSubtitle': 'v1.0 ESTUDIO',
      'historySubtitle': 'v1.0 HISTORIAL',
      'profileSubtitle': 'PERFIL',
      'settingsTitle': 'Ajustes y Servidor',
      'openAiStudio': 'Abrir Estudio IA',
      'library': 'Biblioteca',
      'quickLaunchIdeas': 'IDEAS RÁPIDAS',
      'recentCampaigns': 'CAMPAÑAS RECIENTES',
      'viewAll': 'Ver Todo',
      'configure': 'Configurar',
      'retry': 'Reintentar',
    },
  };

  String _lookup(String key) {
    final code = _localizedValues.containsKey(locale.languageCode)
        ? locale.languageCode
        : 'en';
    return _localizedValues[code]?[key] ??
        _localizedValues['en']?[key] ??
        key;
  }

  String get appTitle => _lookup('appTitle');
  String get engineTagline => _lookup('engineTagline');
  String get navDashboard => _lookup('navDashboard');
  String get navStudio => _lookup('navStudio');
  String get navHistory => _lookup('navHistory');
  String get navProfile => _lookup('navProfile');
  String get dashboardSubtitle => _lookup('dashboardSubtitle');
  String get studioSubtitle => _lookup('studioSubtitle');
  String get historySubtitle => _lookup('historySubtitle');
  String get profileSubtitle => _lookup('profileSubtitle');
  String get settingsTitle => _lookup('settingsTitle');
  String get openAiStudio => _lookup('openAiStudio');
  String get library => _lookup('library');
  String get quickLaunchIdeas => _lookup('quickLaunchIdeas');
  String get recentCampaigns => _lookup('recentCampaigns');
  String get viewAll => _lookup('viewAll');
  String get configure => _lookup('configure');
  String get retry => _lookup('retry');
}

class _GrioLocalizationsDelegate
    extends LocalizationsDelegate<GrioLocalizations> {
  const _GrioLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['en', 'es'].contains(locale.languageCode);

  @override
  Future<GrioLocalizations> load(Locale locale) {
    return SynchronousFuture<GrioLocalizations>(GrioLocalizations(locale));
  }

  @override
  bool shouldReload(_GrioLocalizationsDelegate old) => false;
}

extension GrioLocalizationContext on BuildContext {
  GrioLocalizations get l10n => GrioLocalizations.of(this);
}
