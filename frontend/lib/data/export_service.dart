import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';

import 'models/brew.dart';
import 'models/coffee.dart';
import 'models/recipe.dart';
import 'models/roaster.dart';
import 'models/shopping_item.dart';

/// Baut Backups (JSON) und Tabellen (CSV, deutsch: `;` + Dezimalkomma + BOM).
abstract final class ExportBuilder {
  static String json({
    required List<Coffee> coffees,
    required List<Brew> brews,
    required List<Recipe> recipes,
    required List<Roaster> roasters,
    required List<ShoppingItem> shopping,
    String appVersion = '',
    DateTime? now,
  }) {
    Map<String, dynamic> withId(String id, Map<String, dynamic> m) => {'id': id, ...m};
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'BrewList',
      'version': appVersion,
      'exported_at': (now ?? DateTime.now()).toUtc().toIso8601String(),
      'coffees': [for (final c in coffees) withId(c.id, c.toJson())],
      'brews': [for (final b in brews) withId(b.id, b.toJson())],
      'recipes': [for (final r in recipes) withId(r.id, r.toJson())],
      'roasters': [for (final r in roasters) withId(r.id, r.toJson())],
      'shopping_list': [for (final s in shopping) withId(s.id, s.toJson())],
    });
  }

  static final _num = NumberFormat('0.##', 'de_DE');
  static final _dt = DateFormat('yyyy-MM-dd HH:mm');
  static final _d = DateFormat('yyyy-MM-dd');

  static String _cell(Object? v) {
    if (v == null) return '';
    final s = switch (v) {
      final num n => _num.format(n),
      final DateTime d => (d.hour == 0 && d.minute == 0) ? _d.format(d) : _dt.format(d),
      final List l => l.join(', '),
      _ => v.toString(),
    };
    if (s.contains(RegExp(r'[;"\n\r]'))) return '"${s.replaceAll('"', '""')}"';
    return s;
  }

  static String _table(List<String> header, Iterable<List<Object?>> rows) {
    final b = StringBuffer('\uFEFF')..writeln(header.map(_cell).join(';'));
    for (final r in rows) {
      b.writeln(r.map(_cell).join(';'));
    }
    return b.toString();
  }

  /// Brühungen inkl. Sortenname – die wichtigste Tabelle für Excel/Calc.
  static String brewsCsv(List<Brew> brews, Map<String, Coffee> coffees, Map<String, Recipe> recipes) => _table(
        [
          'Datum', 'Kaffee', 'Rösterei', 'Methode', 'Rezept', 'Dosis (g)', 'Wasser (g)', 'Ratio',
          'Temperatur (°C)', 'Mühle', 'Mahlgrad', 'Brühzeit (s)', 'Bewertung', 'Säure', 'Süße',
          'Körper', 'Bitterkeit', 'Aroma', 'Notizen',
        ],
        brews.map((b) {
          final c = coffees[b.coffeeId];
          return [
            b.brewedAt, c?.name ?? '', c?.roasterName ?? '', b.method.label, recipes[b.recipeId]?.name ?? '',
            b.doseG, b.waterG, double.parse(b.ratio.toStringAsFixed(2)), b.waterTempC, b.grinder, b.grindSetting,
            b.brewTimeSec, b.rating, b.acidity, b.sweetness, b.body, b.bitterness, b.aroma, b.notes,
          ];
        }),
      );

  static String coffeesCsv(List<Coffee> coffees) => _table(
        [
          'Name', 'Rösterei', 'Land', 'Region', 'Höhe', 'Aufbereitung', 'Röstgrad', 'Geschmacksnoten',
          'Kaufdatum', 'Röstdatum', 'Packung (g)', 'Rest (g)', 'Preis (€)', 'Status', 'Favorit',
        ],
        coffees.map((c) => [
              c.name, c.roasterName, c.originCountry, c.originRegion, c.altitude, c.process?.label,
              c.roastLevel?.label, c.tastingNotes, c.purchaseDate, c.roastDate, c.bagSizeG, c.remainingG,
              c.priceEur, c.status.label, c.isFavorite ? 'ja' : 'nein',
            ]),
      );
}

/// Startet den Browser-Download.
Future<void> downloadText(String filename, String content, {String mime = 'text/plain'}) async {
  await FilePicker.saveFile(
    fileName: filename,
    bytes: Uint8List.fromList(utf8.encode(content)),
    mimeType: mime,
  );
}
