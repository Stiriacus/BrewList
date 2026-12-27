import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'data/settings_store.dart';
import 'l10n/l10n.dart';

Future<void> main() async {
  // Saubere URLs (/coffees/abc statt /#/coffees/abc) – Nginx liefert per SPA-Fallback aus.
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  Intl.defaultLocale = 'de_DE';
  await initializeDateFormatting('de_DE');
  await initializeDateFormatting('en_US');
  final prefs = await SharedPreferences.getInstance();
  runApp(ProviderScope(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    child: const BrewListApp(),
  ));
}

class BrewListApp extends ConsumerWidget {
  const BrewListApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(settingsProvider.select((s) => s.language));
    final locale = resolveAppLocale(language, WidgetsBinding.instance.platformDispatcher.locale);
    // Vor dem Aufbau setzen, damit auch Code ohne BuildContext (Enum-Labels,
    // Formatierung, Export) die neue Sprache verwendet.
    setAppLocale(locale);
    return MaterialApp.router(
      title: 'BrewList',
      // Ändert sich die Sprache, alles neu aufbauen (auch zwischengespeicherte Labels).
      key: ValueKey(locale.languageCode),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      scrollBehavior: const AppScrollBehavior(),
      locale: locale,
      supportedLocales: supportedAppLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
