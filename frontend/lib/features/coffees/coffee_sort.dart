import '../../data/models/coffee.dart';
import '../../l10n/l10n.dart';
import 'coffee_providers.dart';

enum CoffeeSort {
  standard,
  name,
  roastNewest,
  roastOldest,
  rating,
  remaining,
  lastBrewed;

  static CoffeeSort fromName(String v) => values.asNameMap()[v] ?? standard;

  String get label => switch (this) {
        standard => l10n.coffeesSortStandard,
        name => l10n.coffeesSortName,
        roastNewest => l10n.coffeesSortRoastNewest,
        roastOldest => l10n.coffeesSortRoastOldest,
        rating => l10n.coffeesSortRating,
        remaining => l10n.coffeesSortRemaining,
        lastBrewed => l10n.coffeesSortLastBrewed,
      };

  /// Vergleich zweier Sorten (bzw. im Regal zweier Packungen). Fehlende Werte
  /// stehen immer hinten, bei Gleichstand entscheidet die Standardreihenfolge.
  int compare(Coffee a, Coffee b, Map<String, CoffeeStats> stats) {
    int by(num? Function(Coffee) key, {bool desc = false}) {
      final (x, y) = (key(a), key(b));
      if (x == null || y == null) return x == y ? 0 : (x == null ? 1 : -1);
      return desc ? y.compareTo(x) : x.compareTo(y);
    }

    num? roast(Coffee c) => c.roastDate?.millisecondsSinceEpoch;
    final r = switch (this) {
      standard => 0,
      name => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      roastNewest => by(roast, desc: true),
      roastOldest => by(roast),
      rating => by((c) => (stats[c.id]?.avgRating ?? 0) > 0 ? stats[c.id]!.avgRating : null, desc: true),
      remaining => by((c) => c.focusBagId == null ? c.totalRemainingG : c.remainingG, desc: true),
      lastBrewed => by((c) => stats[c.id]?.lastBrew?.brewedAt.millisecondsSinceEpoch, desc: true),
    };
    return r != 0 ? r : _standard(a, b);
  }

  /// Aktiv vor Vorrat vor Leer, Favoriten zuerst, dann nach Name.
  static int _standard(Coffee a, Coffee b) {
    final s = a.status.index.compareTo(b.status.index);
    if (s != 0) return s;
    if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }
}
