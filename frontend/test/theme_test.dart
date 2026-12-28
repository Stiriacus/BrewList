import 'dart:math' as math;
import 'dart:ui';

import 'package:brewlist/core/theme.dart';
import 'package:flutter_test/flutter_test.dart';

/// Kontrastverhältnis nach WCAG 2.x.
double contrast(Color a, Color b) {
  double lum(Color c) {
    double ch(double v) => v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
  }

  final (l1, l2) = (lum(a), lum(b));
  return (math.max(l1, l2) + 0.05) / (math.min(l1, l2) + 0.05);
}

void main() {
  tearDown(() => KColors.palette = KPalette.light);

  group('resolvePalette', () {
    test('feste Einstellung schlägt Systemeinstellung', () {
      expect(resolvePalette('light', Brightness.dark), same(KPalette.light));
      expect(resolvePalette('dark', Brightness.light), same(KPalette.dark));
    });
    test('System folgt dem Gerät, Unbekanntes wie System', () {
      expect(resolvePalette('system', Brightness.dark), same(KPalette.dark));
      expect(resolvePalette('system', Brightness.light), same(KPalette.light));
      expect(resolvePalette('quatsch', Brightness.dark), same(KPalette.dark));
    });
  });

  test('AppTheme.build setzt Palette und Helligkeit', () {
    final dark = AppTheme.dark();
    expect(KColors.isDark, isTrue);
    expect(KColors.background, KPalette.dark.background);
    expect(dark.colorScheme.brightness, Brightness.dark);
    expect(dark.scaffoldBackgroundColor, KPalette.dark.background);
    expect(dark.colorScheme.onPrimary, KPalette.dark.onCopper);

    final light = AppTheme.light();
    expect(KColors.isDark, isFalse);
    expect(light.colorScheme.brightness, Brightness.light);
    expect(light.scaffoldBackgroundColor, KPalette.light.background);
  });

  for (final (name, p) in [('hell', KPalette.light), ('dunkel', KPalette.dark)]) {
    group('Kontrast ($name)', () {
      // Fließtext und Sekundärtext auf allen Flächen: WCAG AA (4,5:1).
      for (final (bgName, bg) in [
        ('background', p.background),
        ('surface', p.surface),
        ('surfaceAlt', p.surfaceAlt),
        ('field', p.field),
        ('selectedSurface', p.selectedSurface),
      ]) {
        test('text auf $bgName', () => expect(contrast(p.text, bg), greaterThanOrEqualTo(4.5)));
        test('muted auf $bgName', () => expect(contrast(p.muted, bg), greaterThanOrEqualTo(4.5)));
      }
      // Buttons, Akzent-Text und Statusfarben: mindestens 3:1 (große/fette Schrift, UI-Elemente).
      test('onCopper auf copper', () => expect(contrast(p.onCopper, p.copper), greaterThanOrEqualTo(3)));
      test('onText auf text', () => expect(contrast(p.onText, p.text), greaterThanOrEqualTo(4.5)));
      test('copper auf surface', () => expect(contrast(p.copper, p.surface), greaterThanOrEqualTo(3)));
      for (final (n, c) in [('negative', p.negative), ('positive', p.positive), ('warning', p.warning)]) {
        test('$n auf surface', () => expect(contrast(c, p.surface), greaterThanOrEqualTo(3)));
      }
      test('Chart-Farben heben sich vom Hintergrund ab', () {
        for (final c in p.chart.take(4)) {
          expect(contrast(c, p.surface), greaterThanOrEqualTo(1.6), reason: c.toString());
        }
      });
    });
  }
}
