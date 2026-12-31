import 'package:brewlist/core/brew_math.dart';
import 'package:brewlist/data/models/recipe.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Ratio & Bloom', () {
    test('Wasser = Dosis × Ratio, bei Filter auf ganze Gramm gerundet', () {
      expect(BrewMath.water(15, 16), 240);
      expect(BrewMath.water(15, 16.67), 250);
      expect(BrewMath.water(18.5, 16.2), 300);
    });

    test('Espresso-Ratios werden auf 0,1 g gerundet', () {
      expect(BrewMath.water(18, 2), 36);
      expect(BrewMath.water(18.3, 2.1), 38.4);
    });

    test('Ratio = Wasser / Dosis, 0 bei fehlender Dosis', () {
      expect(BrewMath.ratio(300, 18.5), closeTo(16.216, 0.001));
      expect(BrewMath.ratio(300, 0), 0);
    });

    test('Bloom = 3 × Dosis, nie mehr als Gesamtwasser', () {
      expect(BrewMath.bloom(15), 45);
      expect(BrewMath.bloom(20), 60);
      expect(BrewMath.bloom(18, totalWaterG: 36), 36);
    });

    test('Ratio-Label', () {
      expect(BrewMath.ratioLabel(16), '1:16');
      expect(BrewMath.ratioLabel(16.216), '1:16,2');
      expect(BrewMath.ratioLabel(16.67), '1:16,7');
      expect(BrewMath.ratioLabel(2), '1:2');
      expect(BrewMath.ratioLabel(0), '–');
    });
  });

  group('Phasen-Skalierung', () {
    const phases = [
      RecipePhase(step: 1, title: 'Blooming', waterAddG: 50, durationSec: 45),
      RecipePhase(step: 2, title: '1. Aufguss', waterAddG: 125, durationSec: 45),
      RecipePhase(step: 3, title: '2. Aufguss', waterAddG: 125, durationSec: 45),
      RecipePhase(step: 4, title: 'Drawdown', waterAddG: 0, durationSec: 45),
    ];

    test('skaliert proportional und erhält Dauern', () {
      final s = BrewMath.scalePhases(phases, 600);
      expect(s.map((p) => p.waterAddG), [100, 250, 250, 0]);
      expect(s.map((p) => p.durationSec), [45, 45, 45, 45]);
    });

    test('Summe entspricht exakt der Zielmenge (Rundungsrest in letzter Wasserphase)', () {
      final s = BrewMath.scalePhases(phases, 250);
      expect(s.fold<double>(0, (a, p) => a + p.waterAddG), 250);
      expect(s.last.waterAddG, 0, reason: 'Drawdown bleibt ohne Wasser');
    });

    test('Rezept auf neue Dosis/Ratio', () {
      const r = Recipe(name: 'Test', defaultDoseG: 18.75, defaultRatio: 16, phases: phases);
      final scaled = BrewMath.scaleRecipe(r, doseG: 20, ratio: 15);
      expect(scaled.totalWaterG, 300);
      expect(scaled.defaultDoseG, 20);
      expect(scaled.defaultRatio, 15);
    });

    test('Grammangaben im Anleitungstext werden mitskaliert', () {
      const withText = [
        RecipePhase(step: 1, title: 'Blooming', waterAddG: 50, durationSec: 45, instruction: 'Mit 50 g benetzen'),
        RecipePhase(step: 2, title: '1. Aufguss', waterAddG: 50, durationSec: 20, instruction: 'Langsam bis 100 g gießen'),
        RecipePhase(step: 3, title: '2. Aufguss', waterAddG: 150, durationSec: 20, instruction: 'Kreisend bis 250g gießen, 2 Min. warten'),
      ];
      final s = BrewMath.scalePhases(withText, 275);
      expect(s.map((p) => p.waterAddG), [55, 55, 165]);
      expect(s[0].instruction, 'Mit 55 g benetzen');
      expect(s[1].instruction, 'Langsam bis 110 g gießen', reason: 'entspricht dem angezeigten Phasenziel');
      expect(s[2].instruction, 'Kreisend bis 275g gießen, 2 Min. warten', reason: 'andere Zahlen bleiben');
      expect(BrewMath.scalePhases(withText, 250)[1].instruction, 'Langsam bis 100 g gießen');
    });

    test('Bloom aus dem Rezept, falls Phase 1 eine Bloom-Phase ist', () {
      const r = Recipe(name: 'X', phases: phases);
      expect(BrewMath.recipeBloom(r), 50);
      expect(BrewMath.recipeBloom(r.copyWith(phases: phases.sublist(1))), isNull);
      expect(BrewMath.recipeBloom(null), isNull);
    });

    test('leere bzw. wasserlose Phasen bleiben unverändert', () {
      expect(BrewMath.scalePhases(const [], 300), isEmpty);
      const dry = [RecipePhase(step: 1, title: 'Ziehen', durationSec: 60)];
      expect(BrewMath.scalePhases(dry, 300).single.waterAddG, 0);
    });
  });

  group('Timer-Fortschritt', () {
    const phases = [
      RecipePhase(step: 1, title: 'A', waterAddG: 50, durationSec: 30),
      RecipePhase(step: 2, title: 'B', waterAddG: 100, durationSec: 30),
      RecipePhase(step: 3, title: 'C', durationSec: 30),
    ];

    test('aktive Phase', () {
      expect(BrewMath.phaseIndexAt(phases, 0), 0);
      expect(BrewMath.phaseIndexAt(phases, 29.9), 0);
      expect(BrewMath.phaseIndexAt(phases, 30), 1);
      expect(BrewMath.phaseIndexAt(phases, 89), 2);
      expect(BrewMath.phaseIndexAt(phases, 90), 3, reason: 'alle Phasen erledigt');
    });

    test('kumulierte Ziele und Startzeiten', () {
      expect(BrewMath.cumulativeTargets(phases), [50, 150, 150]);
      expect(BrewMath.phaseStarts(phases), [0, 30, 60]);
    });

    test('Soll-Wassermenge wird in der ersten Phasenhälfte interpoliert', () {
      expect(BrewMath.targetWaterAt(phases, 0), 0);
      expect(BrewMath.targetWaterAt(phases, 7.5), 25);
      expect(BrewMath.targetWaterAt(phases, 15), 50);
      expect(BrewMath.targetWaterAt(phases, 40), closeTo(116.7, 0.1));
      expect(BrewMath.targetWaterAt(phases, 200), 150);
    });
  });

  group('Timer-Signale', () {
    const phases = [
      RecipePhase(step: 1, title: 'Bloom', durationSec: 45),
      RecipePhase(step: 2, title: 'Aufguss', durationSec: 30),
      RecipePhase(step: 3, title: 'Kurz', durationSec: 2),
    ];
    TimerCue? cue(double a, double b) => BrewMath.cueBetween(phases, a, b);

    test('drei Ticks, dann der Wechsel, am Ende „fertig“', () {
      expect(cue(41.9, 41.99), isNull);
      expect([cue(41.9, 42), cue(42.9, 43.1), cue(43.9, 44)], everyElement(TimerCue.tick));
      expect(cue(44.9, 45.01), TimerCue.phase);
      expect(cue(45.01, 45.1), isNull);
      expect(cue(76.9, 77), TimerCue.done);
      expect(cue(80, 81), isNull);
    });

    test('jedes Signal kommt bei 60 Bildern pro Sekunde genau einmal', () {
      final cues = [for (var i = 0; i < 80 * 60; i++) ?cue(i / 60, (i + 1) / 60)];
      expect(cues.where((c) => c == TimerCue.phase), hasLength(2));
      expect(cues.where((c) => c == TimerCue.done), hasLength(1));
      // 3 + 3 + 1: Die 2-Sekunden-Phase hat nur Platz für einen Tick.
      expect(cues.where((c) => c == TimerCue.tick), hasLength(7));
    });

    test('übersprungene Zeit meldet nur das Wichtigste', () {
      expect(cue(10, 50), TimerCue.phase);
      expect(cue(10, 500), TimerCue.done);
      expect(BrewMath.cueBetween(const [], 0, 10), isNull);
    });

    test('Countdown', () {
      expect(BrewMath.secondsToNext(phases, 40), 5);
      expect(BrewMath.secondsToNext(phases, 77), isNull);
    });
  });

  group('Extraktion', () {
    test('Filter: Getränk geschätzt oder gewogen', () {
      expect(BrewMath.extraction(tdsPct: 1.35, doseG: 15, waterG: 250), closeTo(19.8, 0.01));
      expect(BrewMath.extraction(tdsPct: 1.35, doseG: 15, waterG: 250, beverageG: 210), closeTo(18.9, 0.01));
    });

    test('Espresso: Ertrag ist das Getränk; ohne Messung kein Wert', () {
      expect(BrewMath.extraction(tdsPct: 9.5, doseG: 18, waterG: 36, espresso: true), closeTo(19, 0.01));
      expect(BrewMath.extraction(tdsPct: null, doseG: 18, waterG: 36), isNull);
      expect(BrewMath.extraction(tdsPct: 1.3, doseG: 0, waterG: 36), isNull);
    });
  });
}
