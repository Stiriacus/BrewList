import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocketbase/pocketbase.dart';

import 'models/enums.dart';
import 'models/json_utils.dart';
import 'pb_client.dart';
import 'settings_store.dart';

/// Gemeinsame Einstellungen aller Geräte. Der Server hat Vorrang; lokal liegt
/// eine Kopie, damit die App ohne Verbindung mit den letzten Werten startet.
extension SharedSettings on AppSettings {
  Map<String, dynamic> toShared() => {
        'default_grinder': defaultGrinder.trim(),
        'default_method': defaultMethod.api,
        'default_dose_g': defaultDoseG,
        'default_temp_c': defaultTempC,
        'default_ratio': defaultRatio,
        'external_api_url': externalApiUrl.trim(),
        // Leer = Standard der App, damit ein neuer Standard überall ankommt.
        'tile_url': tileUrl.trim() == AppSettings.defaultTileUrl ? '' : tileUrl.trim(),
      };

  /// Übernimmt Serverwerte. Per API nicht gesetzte Zahlen (0) bleiben, wie sie sind.
  AppSettings withShared(Map<String, dynamic> j) {
    double? positive(String key) => (asDouble(j[key]) ?? 0) > 0 ? asDouble(j[key]) : null;
    final method = asNullableString(j['default_method']);
    final tiles = asString(j['tile_url']).trim();
    return copyWith(
      defaultGrinder: asString(j['default_grinder']),
      defaultMethod: method == null ? null : BrewMethod.fromApi(method),
      defaultDoseG: positive('default_dose_g'),
      defaultTempC: positive('default_temp_c'),
      defaultRatio: positive('default_ratio'),
      externalApiUrl: asString(j['external_api_url']),
      tileUrl: tiles.isEmpty ? AppSettings.defaultTileUrl : tiles,
    );
  }

  bool sameShared(AppSettings o) => '${toShared()}' == '${o.toShared()}';
}

const _collection = 'app_settings';
const _recordId = 'brewlistsetting';

final _sharedProvider = StreamProvider<List<Map<String, dynamic>>>(
  (ref) => watchCollection(ref.watch(pbProvider), _collection, (j) => j),
);

final settingsSyncProvider = Provider<SettingsSync>((ref) {
  final sync = SettingsSync(ref);
  ref.listen(_sharedProvider, (_, next) {
    // Ältere Server kennen die Collection nicht: Dann bleibt alles lokal.
    if (next case AsyncData(:final value)) sync._received(value.firstOrNull);
  }, fireImmediately: true);
  return sync;
});

class SettingsSync {
  SettingsSync(this._ref);
  final Ref _ref;

  Future<void> _received(Map<String, dynamic>? remote) async {
    final local = _ref.read(settingsProvider);
    if (remote == null) {
      // Noch nichts auf dem Server: Bisherige Werte dieses Geräts übernehmen.
      if (!local.sameShared(const AppSettings())) await _push(local).catchError((_) {});
      return;
    }
    final next = local.withShared(remote);
    if (!next.sameShared(local)) await _ref.read(settingsProvider.notifier).update(next);
  }

  /// Speichert lokal und auf dem Server.
  Future<void> save(AppSettings s) async {
    await _ref.read(settingsProvider.notifier).update(s);
    await _push(s);
  }

  Future<void> _push(AppSettings s) async {
    final col = _ref.read(pbProvider).collection(_collection);
    try {
      await col.update(_recordId, body: s.toShared());
    } on ClientException catch (e) {
      if (e.statusCode != 404) rethrow;
      await col.create(body: s.toShared());
    }
    requestReload(_collection);
  }
}
