import 'dart:math' as math;

import '../data/models/recipe.dart';
import 'format.dart';

/// Signal des Timers: Countdown-Tick, Phasenwechsel oder Rezept fertig.
enum TimerCue { tick, phase, done }

/// Reine Rechenlogik für Brüh-Rechner und Rezept-Skalierung (ohne Flutter).
abstract final class BrewMath {
  /// Wasser = Dosis × Ratio (auf 1 g gerundet bei Filter, 0,1 g bei Espresso).
  static double water(double doseG, double ratio) => _round(doseG * ratio, ratio < 4 ? 1 : 0);

  /// Ratio = Wasser / Dosis.
  static double ratio(double waterG, double doseG) => doseG <= 0 ? 0 : waterG / doseG;

  /// Bloom-Wasser = 3 × Dosis (Faustregel), nie mehr als die Gesamtwassermenge.
  static double bloom(double doseG, {double? totalWaterG}) {
    final b = _round(doseG * 3, 0);
    return totalWaterG != null && b > totalWaterG ? totalWaterG : b;
  }

  /// Bloom-Menge eines Rezepts, wenn seine erste Phase eine Bloom-Phase ist.
  static double? recipeBloom(Recipe? r) {
    final first = r?.phases.firstOrNull;
    if (first == null || first.waterAddG <= 0) return null;
    return first.title.toLowerCase().contains('bloom') ? first.waterAddG : null;
  }

  /// Formatiert eine Ratio als `1:16,2` bzw. `1:16.2` (je nach Sprache,
  /// eine Nachkommastelle, ohne `,0`).
  static String ratioLabel(double ratio) {
    if (ratio <= 0) return '–';
    return '1:${Fmt.plain(ratio)}';
  }

  /// Skaliert die Wassermengen der Phasen proportional auf [targetWaterG].
  ///
  /// Rundungsreste landen in der letzten Phase mit Wasser, sodass die Summe
  /// exakt der Zielmenge entspricht. Phasen ohne Wasser (Drawdown) bleiben 0,
  /// Dauern bleiben unverändert.
  static List<RecipePhase> scalePhases(List<RecipePhase> phases, double targetWaterG, {int decimals = 0}) {
    final total = phases.fold<double>(0, (s, p) => s + p.waterAddG);
    if (phases.isEmpty) return const [];
    if (total <= 0) return phases;
    final factor = targetWaterG / total;
    final scaled = [for (final p in phases) p.copyWith(waterAddG: _round(p.waterAddG * factor, decimals))];
    final lastIdx = scaled.lastIndexWhere((p) => p.waterAddG > 0);
    if (lastIdx >= 0) {
      final sum = scaled.fold<double>(0, (s, p) => s + p.waterAddG);
      final diff = _round(targetWaterG - sum, decimals);
      if (diff != 0) {
        final p = scaled[lastIdx];
        scaled[lastIdx] = p.copyWith(waterAddG: _round(p.waterAddG + diff, decimals));
      }
    }
    // Grammangaben im Anleitungstext mitskalieren („Langsam bis 100 g gießen“).
    final targets = cumulativeTargets(scaled);
    for (var i = 0; i < scaled.length; i++) {
      final p = scaled[i];
      if (p.instruction.isEmpty || factor == 1) continue;
      scaled[i] = p.copyWith(
        instruction: scaleInstruction(p.instruction, factor, snapTo: [p.waterAddG, targets[i]], decimals: decimals),
      );
    }
    return scaled;
  }

  static final _gramPattern = RegExp(r'(\d+(?:[.,]\d+)?)(\s?g\b)');

  /// Skaliert alle Grammangaben (`100 g`, `50g`) eines Textes um [factor].
  /// Liegt ein Ergebnis nahe an einem Wert aus [snapTo] (Phasen- oder
  /// Zielmenge), wird genau dieser verwendet, damit Text und Anzeige übereinstimmen.
  static String scaleInstruction(String text, double factor, {List<double> snapTo = const [], int decimals = 0}) {
    return text.replaceAllMapped(_gramPattern, (m) {
      final v = double.tryParse(m[1]!.replaceAll(',', '.'));
      if (v == null) return m[0]!;
      var scaled = _round(v * factor, decimals);
      for (final t in snapTo) {
        if (t > 0 && (scaled - t).abs() <= 2) {
          scaled = t;
          break;
        }
      }
      final str = decimals == 0 || scaled == scaled.roundToDouble()
          ? scaled.round().toString()
          : scaled.toStringAsFixed(decimals).replaceAll('.', ',');
      return '$str${m[2]}';
    });
  }

  /// Skaliert ein komplettes Rezept auf neue Dosis/Ratio.
  static Recipe scaleRecipe(Recipe r, {required double doseG, required double ratio}) {
    final target = water(doseG, ratio);
    return r.copyWith(
      defaultDoseG: doseG,
      defaultRatio: ratio,
      phases: scalePhases(r.phases, target, decimals: ratio < 4 ? 1 : 0),
    );
  }

  /// Kumuliertes Zielgewicht am Ende jeder Phase.
  static List<double> cumulativeTargets(List<RecipePhase> phases) {
    var acc = 0.0;
    return [for (final p in phases) acc += p.waterAddG];
  }

  /// Start-Sekunde jeder Phase.
  static List<int> phaseStarts(List<RecipePhase> phases) {
    var acc = 0;
    final starts = <int>[];
    for (final p in phases) {
      starts.add(acc);
      acc += p.durationSec;
    }
    return starts;
  }

  /// Index der aktiven Phase für die vergangene Zeit (−1 vor dem Start,
  /// `phases.length` wenn alle Phasen abgeschlossen sind).
  static int phaseIndexAt(List<RecipePhase> phases, double elapsedSec) {
    if (phases.isEmpty) return -1;
    var acc = 0.0;
    for (var i = 0; i < phases.length; i++) {
      acc += phases[i].durationSec;
      if (elapsedSec < acc) return i;
    }
    return phases.length;
  }

  /// Sekunden bis zum Ende der aktiven Phase, `null` vor/nach dem Rezept.
  static double? secondsToNext(List<RecipePhase> phases, double elapsedSec) {
    final i = phaseIndexAt(phases, elapsedSec);
    if (i < 0 || i >= phases.length) return null;
    return phaseStarts(phases)[i] + phases[i].durationSec - elapsedSec;
  }

  /// Signal, das zwischen zwei Timer-Ständen fällig wurde: je ein Tick 3, 2 und
  /// 1 Sekunde vor dem Phasenende, dann der Phasenwechsel. Wurde mehreres
  /// übersprungen (Tab im Hintergrund), zählt nur das letzte wichtige.
  static TimerCue? cueBetween(List<RecipePhase> phases, double from, double to) {
    TimerCue? cue;
    var start = 0.0;
    for (var i = 0; i < phases.length; i++) {
      final end = start + phases[i].durationSec;
      for (var k = 3; k >= 1; k--) {
        final t = end - k;
        if (t > start && from < t && t <= to) cue ??= TimerCue.tick;
      }
      if (from < end && end <= to) cue = i == phases.length - 1 ? TimerCue.done : TimerCue.phase;
      start = end;
    }
    return cue;
  }

  /// So viel Wasser bleibt je Gramm Kaffee im Filter hängen.
  static const absorption = 2.0;

  /// Getränkemenge: gewogen, sonst Espresso-Ertrag bzw. Wasser minus Rest im
  /// Kaffeemehl. Gleich gerechnet wie in `pb_hooks/lib/brewing.js`.
  static double beverage({required double doseG, required double waterG, double? beverageG, bool espresso = false}) {
    if (beverageG != null && beverageG > 0) return beverageG;
    return espresso ? waterG : math.max(0, waterG - absorption * doseG);
  }

  /// Extraktion in Prozent: gelöster Kaffee im Getränk bezogen auf die Dosis.
  static double? extraction({double? tdsPct, required double doseG, required double waterG, double? beverageG, bool espresso = false}) {
    if (tdsPct == null || tdsPct <= 0 || doseG <= 0) return null;
    return tdsPct * beverage(doseG: doseG, waterG: waterG, beverageG: beverageG, espresso: espresso) / doseG;
  }

  /// Soll-Wassermenge (Gesamt) zu einem Zeitpunkt: innerhalb einer Phase mit
  /// Wasserzugabe linear interpoliert (Gieß-Fortschritt).
  static double targetWaterAt(List<RecipePhase> phases, double elapsedSec) {
    var acc = 0.0;
    var water = 0.0;
    for (final p in phases) {
      final end = acc + p.durationSec;
      if (elapsedSec >= end) {
        water += p.waterAddG;
      } else {
        if (elapsedSec > acc && p.durationSec > 0 && p.waterAddG > 0) {
          // Gießen geschieht typischerweise in der ersten Hälfte der Phase.
          final pourWindow = p.durationSec * 0.5;
          final t = ((elapsedSec - acc) / pourWindow).clamp(0.0, 1.0);
          water += p.waterAddG * t;
        }
        break;
      }
      acc = end;
    }
    return water;
  }

  static double _round(double v, int decimals) {
    if (decimals <= 0) return v.roundToDouble();
    final f = decimals == 1 ? 10.0 : 100.0;
    return (v * f).roundToDouble() / f;
  }
}
