import 'dart:math' as math;

import '../data/models/coffee.dart';
import '../data/models/enums.dart';
import '../l10n/l10n.dart';

/// Abschnitt im Leben einer Packung.
enum FreshStage { unknown, frozen, resting, peak, fading, old }

/// Röstfrische mit Trinkfenster. Eingefrorene Zeit zählt nicht als Alterung.
abstract final class Freshness {
  /// Warnung, wenn der Kaffee wirksam älter ist.
  static const warnAfterDays = 90;

  static int _days(DateTime from, DateTime to) =>
      DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  /// Kalendertage seit der Röstung.
  static int? daysSinceRoast(Coffee c, {DateTime? now}) =>
      c.roastDate == null ? null : _days(c.roastDate!, now ?? DateTime.now());

  /// Wirksames Alter in Tagen: Kalendertage ohne die Zeit im Gefrierfach.
  static int? age(Coffee c, {DateTime? now}) {
    final b = c.bag;
    final total = daysSinceRoast(c, now: now);
    if (b == null || total == null) return total;
    var frozen = b.frozenDays;
    if (b.frozenAt != null) frozen += math.max(0, _days(b.frozenAt!, now ?? DateTime.now()));
    return total < 0 ? total : math.max(0, total - frozen.round());
  }

  /// Trinkfenster in Tagen nach der Röstung: eigenes der Sorte oder nach
  /// Röstgrad. Helle Röstungen brauchen länger und halten länger.
  static (int from, int to) window(Coffee c) {
    final (from, to) = switch (c.roastLevel) {
      RoastLevel.light => (10, 42),
      RoastLevel.dark => (4, 28),
      _ => (7, 35),
    };
    final f = c.peakFromDays ?? from;
    return (f, math.max(f, c.peakToDays ?? to));
  }

  static FreshStage stageOf(Coffee c, {DateTime? now}) {
    if (c.bag?.isFrozen ?? false) return FreshStage.frozen;
    final d = age(c, now: now);
    if (d == null) return FreshStage.unknown;
    final (from, to) = window(c);
    if (d < from) return FreshStage.resting;
    if (d <= to) return FreshStage.peak;
    return d > warnAfterDays ? FreshStage.old : FreshStage.fading;
  }

  /// Nur aktive und vorrätige Packungen werden gewarnt, leere und
  /// eingefrorene nicht.
  static bool needsWarning(Coffee c, {DateTime? now}) =>
      c.status != CoffeeStatus.empty && !(c.bag?.isFrozen ?? false) && (age(c, now: now) ?? 0) > warnAfterDays;

  /// Röstalter für die Anzeige.
  static String label(Coffee c, {DateTime? now}) {
    final d = daysSinceRoast(c, now: now);
    if (d == null) return l10n.coreFreshnessUnknown;
    if (d < 0) return l10n.coreFreshnessFuture(-d);
    if (d == 0) return l10n.coreFreshnessToday;
    return l10n.coreFreshnessDaysAgo(d);
  }

  /// Kurze Einordnung, z. B. „Ruht noch 3 Tage“.
  static String stage(Coffee c, {DateTime? now}) {
    final d = age(c, now: now) ?? 0;
    final (from, to) = window(c);
    return switch (stageOf(c, now: now)) {
      FreshStage.unknown => '',
      FreshStage.frozen => l10n.coreStageFrozen,
      FreshStage.resting => l10n.coreStageResting(from - d),
      FreshStage.peak => l10n.coreStagePeak(to - d),
      FreshStage.fading => l10n.coreStageFading,
      FreshStage.old => l10n.coreStageOver('$warnAfterDays'),
    };
  }
}

/// Füllstand einer Packung für die zweistufige Anzeige.
enum StockLevel { ok, low, out }

extension CoffeeStockLevel on Coffee {
  /// „Knapp“ unter 20 % der Packung bzw. unter 40 g (≈ 2 Tassen), „leer“ bei 0 g.
  /// Volle Vorratspackungen und archivierte leere Packungen zählen nicht als knapp.
  StockLevel get stockLevel {
    if (remainingG <= 0) return StockLevel.out;
    final threshold = bagSizeG > 0 ? (bagSizeG * 0.2).clamp(0, 40) : 40;
    return remainingG < threshold ? StockLevel.low : StockLevel.ok;
  }
}
