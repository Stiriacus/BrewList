import 'dart:convert';
import 'dart:io';

import 'package:brewlist/core/format.dart';
import 'package:brewlist/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('de_DE');
    await initializeDateFormatting('en_US');
  });
  tearDown(() => setAppLocale(const Locale('de')));

  group('Sprachauswahl', () {
    test('System: Deutsch nur für deutschsprachige Systeme, sonst Englisch', () {
      expect(resolveAppLocale('system', const Locale('de', 'AT')), const Locale('de'));
      expect(resolveAppLocale('system', const Locale('fr')), const Locale('en'));
      expect(resolveAppLocale('system', null), const Locale('en'));
      expect(resolveAppLocale('de', const Locale('en')), const Locale('de'));
      expect(resolveAppLocale('en', const Locale('de')), const Locale('en'));
    });

    test('globale Texte folgen der gewählten Sprache', () {
      setAppLocale(const Locale('de'));
      expect(l10n.commonCancel, 'Abbrechen');
      setAppLocale(const Locale('en'));
      expect(l10n.commonCancel, 'Cancel');
    });
  });

  group('Formate je Sprache', () {
    test('Deutsch: Dezimalkomma, € nachgestellt, TT.MM.JJJJ', () {
      setAppLocale(const Locale('de'));
      expect(Fmt.num_(16.25, decimals: 1), '16,3');
      expect(Fmt.num_(1234.5), '1.234,5');
      expect(Fmt.eur(11.9), '11,90\u00a0€');
      expect(Fmt.date(DateTime(2026, 12, 27)), '27.12.2026');
      expect(Fmt.plain(16.67, decimals: 2), '16,67');
      expect(Fmt.plain(16.0), '16');
    });

    test('Englisch: Dezimalpunkt, € vorangestellt, MM/DD/YYYY', () {
      setAppLocale(const Locale('en'));
      expect(Fmt.num_(16.25, decimals: 1), '16.3');
      expect(Fmt.num_(1234.5), '1,234.5');
      expect(Fmt.num_(16.0), '16');
      expect(Fmt.eur(11.9), '€11.90');
      expect(Fmt.date(DateTime(2026, 12, 27)), '12/27/2026');
      expect(Fmt.plain(16.67, decimals: 2), '16.67');
    });

    test('Eingaben werden in beiden Schreibweisen erkannt', () {
      for (final lang in ['de', 'en']) {
        setAppLocale(Locale(lang));
        expect(Fmt.parse('18,5'), 18.5);
        expect(Fmt.parse('18.5'), 18.5);
        expect(Fmt.parse('1.234,5'), 1234.5);
        expect(Fmt.parse('1,234.5'), 1234.5);
      }
    });
  });

  test('Deutsch und Englisch haben dieselben Texte und Platzhalter', () {
    Map<String, dynamic> load(String lang) =>
        jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;
    final de = load('de'), en = load('en');
    Set<String> keys(Map<String, dynamic> m) => m.keys.where((k) => !k.startsWith('@')).toSet();
    expect(keys(en), keys(de));
    final ph = RegExp(r'\{(\w+)[,}]');
    for (final k in keys(de)) {
      final a = ph.allMatches(de[k] as String).map((m) => m[1]).toSet();
      final b = ph.allMatches(en[k] as String).map((m) => m[1]).toSet();
      expect(b, a, reason: 'Platzhalter in "$k"');
      expect((en[k] as String).trim(), isNotEmpty, reason: 'leerer englischer Text in "$k"');
    }
  });
}
