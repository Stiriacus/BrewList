import '../data/models/coffee.dart';
import '../data/models/enums.dart';
import '../l10n/l10n.dart';

/// Röstfrische: Warnung, wenn das Röstdatum älter als [warnAfterDays] ist.
abstract final class Freshness {
  static const warnAfterDays = 90;

  static int? daysSinceRoast(Coffee c, {DateTime? now}) {
    if (c.roastDate == null) return null;
    final n = now ?? DateTime.now();
    final a = DateTime(c.roastDate!.year, c.roastDate!.month, c.roastDate!.day);
    final b = DateTime(n.year, n.month, n.day);
    return b.difference(a).inDays;
  }

  /// Nur aktive und vorrätige Packungen werden gewarnt, leere nicht.
  static bool needsWarning(Coffee c, {DateTime? now}) {
    if (c.status == CoffeeStatus.empty) return false;
    final d = daysSinceRoast(c, now: now);
    return d != null && d > warnAfterDays;
  }

  /// Grobe Einordnung des Röstalters für die Anzeige.
  static String label(Coffee c, {DateTime? now}) {
    final d = daysSinceRoast(c, now: now);
    if (d == null) return l10n.coreFreshnessUnknown;
    if (d < 0) return l10n.coreFreshnessFuture(-d);
    if (d == 0) return l10n.coreFreshnessToday;
    return l10n.coreFreshnessDaysAgo(d);
  }

  static String stage(Coffee c, {DateTime? now}) {
    final d = daysSinceRoast(c, now: now);
    if (d == null) return '';
    if (d < 5) return l10n.coreStageDegassing;
    if (d <= 35) return l10n.coreStageOptimal;
    if (d <= warnAfterDays) return l10n.coreStageGood;
    return l10n.coreStageOver('$warnAfterDays');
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
