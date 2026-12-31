import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'data/auth.dart';
import 'data/settings_store.dart';
import 'features/login/login_screen.dart';
import 'l10n/html_lang.dart';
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

class BrewListApp extends ConsumerStatefulWidget {
  const BrewListApp({super.key});

  @override
  ConsumerState<BrewListApp> createState() => _BrewListAppState();
}

class _BrewListAppState extends ConsumerState<BrewListApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Systemeinstellung hell/dunkel geändert → bei „System“ neu aufbauen.
  @override
  void didChangePlatformBrightness() => setState(() {});

  // Zurück in der App: Gilt die Anmeldung noch?
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) ref.read(accessProvider.notifier).recheck();
  }

  @override
  void didChangeLocales(List<Locale>? locales) => setState(() {});

  @override
  Widget build(BuildContext context) {
    final (language, themeMode) = ref.watch(settingsProvider.select((s) => (s.language, s.themeMode)));
    final dispatcher = WidgetsBinding.instance.platformDispatcher;
    final locale = resolveAppLocale(language, dispatcher.locale);
    final palette = resolvePalette(themeMode, dispatcher.platformBrightness);
    // Vor dem Aufbau setzen, damit auch Code ohne BuildContext (Enum-Labels,
    // Formatierung, Export, Farb-Tokens) Sprache und Palette verwendet.
    setAppLocale(locale);
    final theme = AppTheme.build(palette);
    setDocumentColors(palette.background, dark: palette.brightness == Brightness.dark);
    return MaterialApp.router(
      title: 'BrewList',
      // Ändern sich Sprache oder Helligkeit, alles neu aufbauen – auch Stellen,
      // die Texte oder Farben beim Aufbau übernommen haben.
      key: ValueKey('${locale.languageCode}-${palette.brightness.name}'),
      debugShowCheckedModeBanner: false,
      theme: theme,
      scrollBehavior: const AppScrollBehavior(),
      locale: locale,
      supportedLocales: supportedAppLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(routerProvider),
      builder: (_, child) => LoginGate(child: child!),
    );
  }
}
