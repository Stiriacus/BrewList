import '../data/models/coffee.dart';
import '../data/models/enums.dart';

/// Ergebnis einer Bestandsänderung für eine Kaffeesorte.
class StockChange {
  const StockChange({required this.coffeeId, required this.remainingG, required this.status, required this.depleted});

  final String coffeeId;
  final double remainingG;
  final CoffeeStatus status;

  /// `true`, wenn der Bestand durch diese Änderung auf ≤ 0 g gefallen ist.
  final bool depleted;
}

/// Reine Bestandslogik: Brühungen ziehen ihre Dosis von `remaining_g` ab.
abstract final class Inventory {
  /// Berechnet die neuen Bestände, wenn eine Brühung angelegt, geändert oder
  /// gelöscht wird. `old*` ist der vorherige Zustand (null beim Anlegen),
  /// `new*` der neue Zustand (null beim Löschen).
  ///
  /// Wechselt die Brühung die Sorte, bekommt die alte Sorte ihre Dosis zurück
  /// und die neue wird belastet.
  static List<StockChange> applyBrewChange({
    required Map<String, Coffee> coffees,
    String? oldCoffeeId,
    double oldDoseG = 0,
    String? newCoffeeId,
    double newDoseG = 0,
  }) {
    final deltas = <String, double>{};
    if (oldCoffeeId != null && oldCoffeeId.isNotEmpty) {
      deltas[oldCoffeeId] = (deltas[oldCoffeeId] ?? 0) + oldDoseG;
    }
    if (newCoffeeId != null && newCoffeeId.isNotEmpty) {
      deltas[newCoffeeId] = (deltas[newCoffeeId] ?? 0) - newDoseG;
    }

    final changes = <StockChange>[];
    deltas.forEach((id, delta) {
      final c = coffees[id];
      if (c == null || delta == 0) return;
      final before = c.remainingG;
      final raw = before + delta;
      final remaining = _round1(raw < 0 ? 0 : raw);
      // Eine Brühung aus dem Vorrat öffnet die Packung automatisch.
      var status = c.status;
      if (delta < 0 && status == CoffeeStatus.stock) status = CoffeeStatus.active;
      // Gibt eine Korrektur Bestand zurück, wird eine leere Packung wieder aktiv.
      if (delta > 0 && status == CoffeeStatus.empty && remaining > 0) status = CoffeeStatus.active;
      changes.add(StockChange(
        coffeeId: id,
        remainingG: remaining,
        status: status,
        depleted: delta < 0 && raw <= 0,
      ));
    });
    return changes;
  }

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
    if (d == null) return 'Röstdatum unbekannt';
    if (d < 0) return 'Röstung in ${-d} Tagen';
    if (d == 0) return 'Heute geröstet';
    if (d == 1) return 'Geröstet vor 1 Tag';
    return 'Geröstet vor $d Tagen';
  }

  static String stage(Coffee c, {DateTime? now}) {
    final d = daysSinceRoast(c, now: now);
    if (d == null) return '';
    if (d < 5) return 'Ausgasen';
    if (d <= 35) return 'Optimal';
    if (d <= warnAfterDays) return 'Gut';
    return 'Über 90 Tage';
  }
}
