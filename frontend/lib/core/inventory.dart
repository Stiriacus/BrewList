import '../data/models/coffee.dart';
import '../data/models/enums.dart';
import '../l10n/l10n.dart';

/// Ergebnis einer Bestandsänderung für eine Kaffeesorte.
class StockChange {
  const StockChange({required this.coffeeId, required this.remainingG, required this.status, required this.depleted});

  final String coffeeId;
  final double remainingG;
  final CoffeeStatus status;

  /// `true`, wenn der Bestand durch diese Änderung auf ≤ 0 g gefallen ist.
  final bool depleted;
}

/// Ergebnis einer Brühungs-Änderung: neue Bestände und die tatsächlich
/// abgezogene Menge (kann bei zu wenig Restbestand kleiner als die Dosis sein).
class InventoryResult {
  const InventoryResult(this.changes, this.deductedG);

  final List<StockChange> changes;

  /// Menge, die der neuen Sorte wirklich abgezogen wurde – wird an der
  /// Brühung gespeichert, damit Bearbeiten/Löschen exakt diese Menge zurückbucht.
  final double deductedG;
}

/// Reine Bestandslogik: Brühungen ziehen ihre Dosis von `remaining_g` ab.
abstract final class Inventory {
  /// Berechnet die neuen Bestände, wenn eine Brühung angelegt, geändert oder
  /// gelöscht wird. `old*` ist der vorherige Zustand (null beim Anlegen),
  /// `new*` der neue Zustand (null beim Löschen).
  ///
  /// [oldDeductedG] ist die Menge, die die Brühung beim letzten Speichern
  /// wirklich abgezogen hat; nur diese wird zurückgebucht. So entsteht kein
  /// Kaffee aus dem Nichts, wenn eine Brühung mehr Dosis hatte als Bestand da war.
  /// Wechselt die Brühung die Sorte, bekommt die alte Sorte ihre Menge zurück
  /// und die neue wird belastet.
  static InventoryResult apply({
    required Map<String, Coffee> coffees,
    String? oldCoffeeId,
    double oldDeductedG = 0,
    String? newCoffeeId,
    double newDoseG = 0,
  }) {
    final oldId = (oldCoffeeId?.isEmpty ?? true) ? null : oldCoffeeId;
    final newId = (newCoffeeId?.isEmpty ?? true) ? null : newCoffeeId;
    final changes = <StockChange>[];
    var deducted = 0.0;

    for (final id in {oldId, newId}.whereType<String>()) {
      final c = coffees[id];
      if (c == null) continue;
      final refund = id == oldId ? oldDeductedG : 0.0;
      final want = id == newId ? newDoseG : 0.0;
      if (refund == 0 && want == 0) continue;
      final available = c.remainingG + refund;
      final take = want <= 0 ? 0.0 : (want < available ? want : (available < 0 ? 0.0 : available));
      if (id == newId) deducted = _round1(take);
      final remaining = _round1(available - take);

      var status = c.status;
      // Eine Brühung aus dem Vorrat öffnet die Packung automatisch.
      if (want > 0 && status == CoffeeStatus.stock) status = CoffeeStatus.active;
      // Gibt eine Korrektur Bestand zurück, wird eine leere Packung wieder aktiv.
      if (status == CoffeeStatus.empty && remaining > c.remainingG && remaining > 0) status = CoffeeStatus.active;
      final depleted = want > 0 && remaining <= 0 && c.remainingG + refund - want <= 0;
      if (remaining == c.remainingG && status == c.status) continue;
      changes.add(StockChange(
        coffeeId: id,
        remainingG: remaining,
        status: status,
        depleted: depleted,
      ));
    }
    return InventoryResult(changes, deducted);
  }

  /// Bequemlichkeits-Variante, die nur die Bestandsänderungen liefert.
  static List<StockChange> applyBrewChange({
    required Map<String, Coffee> coffees,
    String? oldCoffeeId,
    double oldDoseG = 0,
    String? newCoffeeId,
    double newDoseG = 0,
  }) =>
      apply(
        coffees: coffees,
        oldCoffeeId: oldCoffeeId,
        oldDeductedG: oldDoseG,
        newCoffeeId: newCoffeeId,
        newDoseG: newDoseG,
      ).changes;

  static double _round1(double v) => (v * 10).roundToDouble() / 10;
}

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
