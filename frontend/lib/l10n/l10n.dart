import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'gen/app_localizations.dart';
import 'html_lang.dart';

export 'gen/app_localizations.dart';

/// Unterstützte Sprachen. Deutsch ist die Ausgangssprache.
const supportedAppLocales = [Locale('de'), Locale('en')];

AppLocalizations _current = lookupAppLocalizations(const Locale('de'));
Locale _currentLocale = const Locale('de');

/// Texte der aktuell gewählten Sprache für Code ohne [BuildContext]
/// (Enum-Labels, Formatierung, Export, Statistik-Logik).
/// In Widgets bevorzugt `context.l10n` verwenden.
AppLocalizations get l10n => _current;

/// Aktuelle Sprache, z. B. `de` oder `en`.
Locale get currentAppLocale => _currentLocale;

/// `true`, wenn Zahlen mit Dezimalkomma formatiert werden.
bool get usesDecimalComma => _currentLocale.languageCode == 'de';

/// Wählt aus der gewünschten Sprache (`system`, `de`, `en`) und der Systemsprache
/// die tatsächliche Sprache: Deutsch für deutschsprachige Systeme, sonst Englisch.
Locale resolveAppLocale(String setting, Locale? system) {
  if (setting == 'de' || setting == 'en') return Locale(setting);
  return system?.languageCode == 'de' ? const Locale('de') : const Locale('en');
}

/// Setzt die globale Sprache (Texte und `Intl`-Formate). Wird beim Start und
/// bei jeder Sprachänderung vor dem Neuaufbau der App aufgerufen.
void setAppLocale(Locale locale) {
  _currentLocale = locale;
  _current = lookupAppLocalizations(locale);
  Intl.defaultLocale = intlLocaleTag;
  setDocumentLanguage(locale.languageCode);
}

/// Locale-Kennung für `intl` (z. B. `de_DE`, `en_US`).
String get intlLocaleTag => _currentLocale.languageCode == 'de' ? 'de_DE' : 'en_US';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
