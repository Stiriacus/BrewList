import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/enums.dart';

/// Wird in `main()` mit der echten Instanz überschrieben.
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPrefsProvider must be overridden'),
);

/// Geräte-lokale Einstellungen (Equipment-Defaults, Server-URL, Datenquellen).
class AppSettings {
  const AppSettings({
    this.serverUrl = '',
    this.defaultGrinder = '',
    this.defaultMethod = BrewMethod.v60,
    this.defaultDoseG = 15,
    this.defaultTempC = 93,
    this.defaultRatio = 16,
    this.externalApiUrl = '',
    this.tileUrl = defaultTileUrl,
    this.language = 'system',
    this.themeMode = 'system',
    this.timerSound = true,
    this.coffeeSort = 'standard',
  });

  static const defaultTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  /// Leer = gleiche Herkunft wie die Web-App (Nginx leitet `/api` weiter).
  final String serverUrl;
  final String defaultGrinder;
  final BrewMethod defaultMethod;
  final double defaultDoseG;
  final double defaultTempC;
  final double defaultRatio;

  /// Optionale externe Kaffee-API, `{q}` wird durch den Suchbegriff ersetzt.
  final String externalApiUrl;
  final String tileUrl;

  /// `system` (Browsersprache), `de` oder `en`.
  final String language;

  /// Darstellung: `system`, `light` oder `dark`.
  final String themeMode;

  /// Signaltöne im Brüh-Assistenten.
  final bool timerSound;

  /// Sortierung der Kaffeeliste (Name aus `CoffeeSort`).
  final String coffeeSort;

  AppSettings copyWith({
    String? serverUrl,
    String? defaultGrinder,
    BrewMethod? defaultMethod,
    double? defaultDoseG,
    double? defaultTempC,
    double? defaultRatio,
    String? externalApiUrl,
    String? tileUrl,
    String? language,
    String? themeMode,
    bool? timerSound,
    String? coffeeSort,
  }) =>
      AppSettings(
        serverUrl: serverUrl ?? this.serverUrl,
        defaultGrinder: defaultGrinder ?? this.defaultGrinder,
        defaultMethod: defaultMethod ?? this.defaultMethod,
        defaultDoseG: defaultDoseG ?? this.defaultDoseG,
        defaultTempC: defaultTempC ?? this.defaultTempC,
        defaultRatio: defaultRatio ?? this.defaultRatio,
        externalApiUrl: externalApiUrl ?? this.externalApiUrl,
        tileUrl: tileUrl ?? this.tileUrl,
        language: language ?? this.language,
        themeMode: themeMode ?? this.themeMode,
        timerSound: timerSound ?? this.timerSound,
        coffeeSort: coffeeSort ?? this.coffeeSort,
      );
}

class SettingsNotifier extends Notifier<AppSettings> {
  static const _p = 'brewlist.';

  SharedPreferences get _prefs => ref.read(sharedPrefsProvider);

  @override
  AppSettings build() {
    final p = ref.watch(sharedPrefsProvider);
    return AppSettings(
      serverUrl: p.getString('${_p}serverUrl') ?? '',
      defaultGrinder: p.getString('${_p}grinder') ?? '',
      defaultMethod: BrewMethod.fromApi(p.getString('${_p}method') ?? 'v60'),
      defaultDoseG: p.getDouble('${_p}dose') ?? 15,
      defaultTempC: p.getDouble('${_p}temp') ?? 93,
      defaultRatio: p.getDouble('${_p}ratio') ?? 16,
      externalApiUrl: p.getString('${_p}externalApi') ?? '',
      tileUrl: p.getString('${_p}tileUrl') ?? AppSettings.defaultTileUrl,
      language: p.getString('${_p}language') ?? 'system',
      themeMode: p.getString('${_p}themeMode') ?? 'system',
      timerSound: p.getBool('${_p}timerSound') ?? true,
      coffeeSort: p.getString('${_p}coffeeSort') ?? 'standard',
    );
  }

  Future<void> update(AppSettings s) async {
    state = s;
    await _prefs.setString('${_p}serverUrl', s.serverUrl.trim());
    await _prefs.setString('${_p}grinder', s.defaultGrinder.trim());
    await _prefs.setString('${_p}method', s.defaultMethod.api);
    await _prefs.setDouble('${_p}dose', s.defaultDoseG);
    await _prefs.setDouble('${_p}temp', s.defaultTempC);
    await _prefs.setDouble('${_p}ratio', s.defaultRatio);
    await _prefs.setString('${_p}externalApi', s.externalApiUrl.trim());
    await _prefs.setString('${_p}tileUrl', s.tileUrl.trim().isEmpty ? AppSettings.defaultTileUrl : s.tileUrl.trim());
    await _prefs.setString('${_p}language', s.language);
    await _prefs.setString('${_p}themeMode', s.themeMode);
    await _prefs.setBool('${_p}timerSound', s.timerSound);
    await _prefs.setString('${_p}coffeeSort', s.coffeeSort);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
