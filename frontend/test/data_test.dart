import 'dart:convert';
import 'dart:typed_data';

import 'package:brewlist/core/format.dart';
import 'package:brewlist/data/backup_service.dart';
import 'package:brewlist/data/export_service.dart';
import 'package:brewlist/data/external_coffee_api.dart';
import 'package:brewlist/data/models/bag.dart';
import 'package:brewlist/data/models/brew.dart';
import 'package:brewlist/data/models/coffee.dart';
import 'package:brewlist/data/models/enums.dart';
import 'package:brewlist/data/models/recipe.dart';
import 'package:brewlist/data/models/roaster.dart';
import 'package:brewlist/data/scale/scale_protocols.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('de_DE'));

  group('Modelle ↔ PocketBase-JSON', () {
    test('Coffee: Enums, Datum, Notizen und leerer Preis', () {
      final c = Coffee.fromJson({
        'id': 'x',
        'name': 'Kenia',
        'process': 'washed',
        'roast_level': 'light',
        'tasting_notes': ['Beere', 'Zitrus'],
      });
      expect(c.process, Process.washed);
      expect(c.roastLevel, RoastLevel.light);
      expect(c.tastingNotes, ['Beere', 'Zitrus']);
      expect(c.toJson()['tasting_notes'], ['Beere', 'Zitrus']);
    });

    test('Bag: Datum, Füllstand, Status und leerer Preis', () {
      final b = Bag.fromJson({
        'id': 'b',
        'coffee_id': 'x',
        'roast_date': '2026-12-01 00:00:00.000Z',
        'size_g': 250,
        'remaining_g': 140,
        'price_eur': 0,
        'status': 'stock',
      });
      expect(b.roastDate!.toUtc(), DateTime.utc(2026, 12));
      expect(b.priceEur, isNull, reason: '0 € = kein Preis');
      expect(b.fillLevel, closeTo(0.56, 1e-9));
      expect(b.toJson()['status'], 'stock');
    });

    test('Brew: Ratio wird immer berechnet', () {
      final b = Brew.fromJson({'coffee_id': 'c', 'dose_g': 18.5, 'water_g': 300, 'ratio': 99, 'brewed_at': '2026-12-27 08:00:00.000Z'});
      expect(b.ratio, closeTo(16.216, 0.001));
      expect(b.toJson()['ratio'], 16.22);
    });

    test('Brew: abgezogene Menge wird gelesen, aber nie gesendet', () {
      final b = Brew.fromJson({'coffee_id': 'c', 'bag_id': 'b', 'dose_g': 15, 'stock_deducted_g': 10});
      expect((b.bagId, b.stockDeductedG), ('b', 10));
      expect(b.toJson().containsKey('stock_deducted_g'), isFalse);
    });

    test('Recipe: Phasen werden sortiert und neu nummeriert', () {
      final r = Recipe.fromJson({
        'name': 'X',
        'phases': [
          {'step': 2, 'title': 'B', 'water_add_g': 100, 'duration_sec': 30},
          {'step': 1, 'title': 'A', 'water_add_g': 50, 'duration_sec': 45},
        ],
      });
      expect(r.phases.map((p) => p.title), ['A', 'B']);
      expect(r.totalWaterG, 150);
      expect(r.totalDurationSec, 75);
      expect((r.toJson()['phases'] as List).map((p) => p['step']), [1, 2]);
    });

    test('Roaster: (0,0) gilt als kein Standort', () {
      expect(Roaster.fromJson({'name': 'A', 'latitude': 0, 'longitude': 0}).hasLocation, isFalse);
      expect(Roaster.fromJson({'name': 'A', 'latitude': 52.5, 'longitude': 13.4}).hasLocation, isTrue);
    });
  });

  group('Zahlen-Parsing (de/en)', () {
    test('Dezimalkomma und -punkt', () {
      expect(Fmt.parse('18,5'), 18.5);
      expect(Fmt.parse('18.5'), 18.5);
      expect(Fmt.parse('1.234,5'), 1234.5);
      expect(Fmt.parse(' 300 g'), 300);
      expect(Fmt.parse(''), isNull);
      expect(Fmt.parse('abc'), isNull);
    });

    test('Formatierung', () {
      expect(Fmt.num_(16.0), '16');
      expect(Fmt.num_(16.25, decimals: 1), '16,3');
      expect(Fmt.duration(165), '2:45');
      expect(Fmt.clock(102.7), '01:42');
    });
  });

  group('Export', () {
    final coffee = Coffee(id: 'c', name: 'Kenia; "AA"', roasterName: 'Röster', tastingNotes: const ['Beere'], bags: const [Bag(id: 'b', priceEur: 16.5)]);
    final brew = Brew(coffeeId: 'c', brewedAt: DateTime(2026, 12, 27, 8, 30), doseG: 18.5, waterG: 300, rating: 4.5, notes: 'gut');

    test('CSV: BOM, Semikolon, Dezimalkomma und Quoting', () {
      final csv = ExportBuilder.brewsCsv([brew], {'c': coffee}, const {});
      expect(csv.startsWith('\uFEFF'), isTrue);
      final lines = csv.substring(1).trim().split('\n');
      expect(lines.first.split(';').first, 'Datum');
      expect(lines[1], contains('"Kenia; ""AA"""'));
      expect(lines[1], contains(';18,5;300;16,22;'));
      expect(lines[1], contains(';V60;'), reason: 'deutsche Labels statt enum.name');
      expect(lines[1], contains('2026-12-27 08:30'));
    });

    test('Backup: ZIP mit Fotos hin und zurück, JSON von Version 1.0, fremde Dateien', () {
      final data = {
        'app': 'BrewList',
        'coffees': [
          {'id': 'c', 'name': 'Äthiopien'},
        ],
      };
      final zip = BackupContent(data, [BackupImage('coffees', 'c', 'foto.jpg', Uint8List.fromList([1, 2, 3]))]).toZip();
      final back = BackupContent.parse(zip);
      expect(back.data, data);
      expect(back.images.single.bytes, [1, 2, 3]);
      expect((back.images.single.collection, back.images.single.recordId, back.images.single.filename), ('coffees', 'c', 'foto.jpg'));

      final plain = BackupContent.parse(utf8.encode(jsonEncode(data)));
      expect(plain.count('coffees'), 1);
      expect(plain.images, isEmpty);
      expect(() => BackupContent.parse(utf8.encode('{"a":1}')), throwsFormatException);
      expect(() => BackupContent.parse(utf8.encode('kein json')), throwsFormatException);
    });
  });

  group('Externe Kaffee-API', () {
    test('verschiedene Feldnamen werden gemappt', () {
      final items = ExternalCoffeeApiService.parseResponse({
        'results': [
          {
            'id': 7,
            'title': 'Guji Natural',
            'roaster': {'name': 'Rösterei X'},
            'country': 'Ethiopia',
            'elevation': 2100,
            'processing': 'Natural',
            'roast': 'Light',
            'flavor_notes': 'Blueberry, Cocoa',
          },
          {'name': ''},
        ],
      });
      expect(items, hasLength(1));
      final t = items.single;
      expect(t.name, 'Guji Natural');
      expect(t.roasterName, 'Rösterei X');
      expect(t.altitude, '2100m');
      expect(t.process, Process.natural);
      expect(t.roastLevel, RoastLevel.light);
      expect(t.tastingNotes, ['Blueberry', 'Cocoa']);
    });

    test('Suche über mehrere Begriffe', () {
      const t = CoffeeTemplate(sourceId: '1', name: 'Kenia Nyeri AA', originCountry: 'Kenia', tastingNotes: ['Johannisbeere']);
      expect(t.matches('kenia johannis'), isTrue);
      expect(t.matches('kenia schokolade'), isFalse);
    });
  });

  group('Bluetooth-Waage', () {
    test('Decent Scale', () {
      expect(parseDecent(Uint8List.fromList([0x03, 0xCE, 0x06, 0xBC, 0, 0, 0])), 172.4);
      expect(parseDecent(Uint8List.fromList([0x03, 0xCE, 0xFF, 0xF6, 0, 0, 0])), -1.0);
      expect(parseDecent(Uint8List.fromList([0x03, 0x0A, 0, 0])), isNull);
    });

    test('Felicita', () {
      final d = Uint8List.fromList([0x01, 0x02, 0x2B, ...'017240'.codeUnits, 0x20, 0x67]);
      expect(parseFelicita(d), 172.4);
    });

    test('Standard Weight Scale Service (5-g-Auflösung)', () {
      expect(parseWeightScaleService(Uint8List.fromList([0x00, 0x22, 0x00])), 170);
    });

    test('Flow-Rate über gleitendes Fenster', () {
      final t0 = DateTime(2026);
      final r = [
        ScaleReading(100, t0),
        ScaleReading(104, t0.add(const Duration(seconds: 1))),
        ScaleReading(108.4, t0.add(const Duration(seconds: 2))),
      ];
      expect(flowRate(r), closeTo(4.2, 1e-9));
      expect(flowRate(r.sublist(0, 1)), 0);
    });
  });
}
