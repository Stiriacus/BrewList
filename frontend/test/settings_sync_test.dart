import 'package:brewlist/data/models/enums.dart';
import 'package:brewlist/data/settings_store.dart';
import 'package:brewlist/data/settings_sync.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const local = AppSettings(serverUrl: 'http://x', defaultGrinder: 'C40', defaultMethod: BrewMethod.aeropress, defaultDoseG: 18, themeMode: 'dark');

  test('hin und zurück, Gerätewerte bleiben lokal', () {
    final other = const AppSettings(language: 'en').withShared(local.toShared());
    expect(other.sameShared(local), isTrue);
    expect((other.serverUrl, other.themeMode, other.language), ('', 'system', 'en'));
    expect(local.toShared().keys, isNot(contains('server_url')));
  });

  test('per API teilweise gefüllter Eintrag überschreibt nur Vorhandenes', () {
    final s = local.withShared({'default_grinder': 'Niche', 'default_dose_g': 0, 'default_method': '', 'tile_url': ''});
    expect((s.defaultGrinder, s.defaultDoseG, s.defaultMethod, s.tileUrl), ('Niche', 18, BrewMethod.aeropress, AppSettings.defaultTileUrl));
  });
}
