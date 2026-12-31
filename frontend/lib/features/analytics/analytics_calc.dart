import 'package:collection/collection.dart';

import '../../data/models/brew.dart';
import '../../data/models/coffee.dart';
import '../../data/models/enums.dart';
import '../../l10n/l10n.dart';

enum Period {
  week(7),
  month(30),
  year(365),
  all(null);

  const Period(this.days);
  final int? days;

  String get label => switch (this) {
        Period.week => l10n.insightsPeriodWeek,
        Period.month => l10n.insightsPeriodMonth,
        Period.year => l10n.insightsPeriodYear,
        Period.all => l10n.insightsPeriodAll,
      };
}

class SeriesPoint {
  const SeriesPoint(this.start, this.label, this.cups, this.grams, this.avgRating);
  final DateTime start;
  final String label;
  final int cups;
  final double grams;
  final double avgRating;
}

class Share<T> {
  const Share(this.key, this.count, this.fraction);
  final T key;
  final int count;
  final double fraction;
}

class RankedCoffee {
  const RankedCoffee(this.coffee, this.avgRating, this.brews);
  final Coffee coffee;
  final double avgRating;
  final int brews;
}

class SweetSpot {
  const SweetSpot({required this.basedOn, this.tempC, this.ratio, this.grindSetting, this.grinder, this.method, this.rating = 0});
  final int basedOn;
  final double? tempC;
  final double? ratio;
  final String? grindSetting;
  final String? grinder;
  final BrewMethod? method;
  final double rating;
}

/// Reine Aggregationen für das Dashboard (testbar ohne Flutter).
class Analytics {
  Analytics({required List<Brew> brews, required this.coffees, required this.period, DateTime? now})
      : now = now ?? DateTime.now() {
    firstBrewAt = brews.isEmpty ? null : brews.map((b) => b.brewedAt).reduce((a, b) => a.isBefore(b) ? a : b);
    final from = period.days == null ? null : _dayStart(this.now).subtract(Duration(days: period.days! - 1));
    this.from = from;
    this.brews = brews.where((b) => from == null || !b.brewedAt.isBefore(from)).where((b) => !b.brewedAt.isAfter(this.now)).toList()
      ..sort((a, b) => a.brewedAt.compareTo(b.brewedAt));
  }

  final Map<String, Coffee> coffees;
  final Period period;
  final DateTime now;
  late final DateTime? from;

  /// Erste Brühung überhaupt (unabhängig vom Zeitraum).
  late final DateTime? firstBrewAt;
  late final List<Brew> brews;

  static DateTime _dayStart(DateTime d) => DateTime(d.year, d.month, d.day);

  int get brewCount => brews.length;

  /// Anzahl Tage im Zeitraum, höchstens seit der ersten Brühung überhaupt –
  /// sonst ergäbe „1 Jahr“ bei 8 Wochen Daten einen viel zu kleinen Schnitt.
  int get days {
    final since = firstBrewAt == null ? null : _dayStart(now).difference(_dayStart(firstBrewAt!)).inDays + 1;
    if (period.days == null) return since ?? 1;
    if (since == null) return period.days!;
    return since < period.days! ? (since < 1 ? 1 : since) : period.days!;
  }

  double get avgPerDay => brewCount / days;

  double get gramsUsed => brews.fold(0, (s, b) => s + b.doseG);

  /// Kaffeekosten der gebrühten Tassen (Dosis × Preis pro Gramm).
  double get consumptionCost => brews.fold(0, (s, b) => s + b.doseG * (_pricePerGram(b) ?? 0));

  /// Preis der verwendeten Packung (ohne Zuordnung: der aktuellen).
  double? _pricePerGram(Brew b) {
    final c = coffees[b.coffeeId];
    return (c?.bagById(b.bagId) ?? c?.bag)?.pricePerGram;
  }

  double? get avgCostPerCup {
    final priced = brews.where((b) => _pricePerGram(b) != null).length;
    return priced == 0 ? null : consumptionCost / priced;
  }

  /// Ausgaben für im Zeitraum gekaufte Packungen.
  double get spend => coffees.values.expand((c) => c.bags).where((c) {
        final d = c.purchaseDate ?? c.created;
        if (d == null || c.priceEur == null) return false;
        return (from == null || !d.isBefore(from!)) && !d.isAfter(now);
      }).fold(0, (s, c) => s + c.priceEur!);

  double get avgRating {
    final rated = brews.where((b) => b.rating > 0).toList();
    return rated.isEmpty ? 0 : rated.fold<double>(0, (s, b) => s + b.rating) / rated.length;
  }

  List<Share<BrewMethod>> get methodShares => _shares(brews.map((b) => b.method));

  Share<BrewMethod>? get favoriteMethod => methodShares.firstOrNull;

  List<Share<String>> get originShares => _shares(brews.map((b) {
        final c = coffees[b.coffeeId]?.originCountry ?? '';
        return c.isEmpty ? l10n.insightsUnknown : c;
      }));

  static List<Share<T>> _shares<T>(Iterable<T> items) {
    final counts = <T, int>{};
    for (final i in items) {
      counts[i] = (counts[i] ?? 0) + 1;
    }
    final total = counts.values.fold(0, (a, b) => a + b);
    return counts.entries.map((e) => Share(e.key, e.value, total == 0 ? 0.0 : e.value / total)).toList()
      // List.sort ist nicht stabil → bei Gleichstand alphabetisch.
      ..sort((a, b) {
        final c = b.count.compareTo(a.count);
        return c != 0 ? c : _label(a.key).compareTo(_label(b.key));
      });
  }

  static String _label(Object? k) => (k is BrewMethod ? k.label : '$k').toLowerCase();

  /// Aromen gewichtet nach Anzahl der Brühungen der jeweiligen Sorte.
  Map<String, int> get aromaWeights {
    final w = <String, int>{};
    for (final b in brews) {
      for (final n in coffees[b.coffeeId]?.tastingNotes ?? const <String>[]) {
        final key = n.trim();
        if (key.isEmpty) continue;
        w[key] = (w[key] ?? 0) + 1;
      }
    }
    return Map.fromEntries(w.entries.sorted((a, b) {
      final c = b.value.compareTo(a.value);
      return c != 0 ? c : a.key.toLowerCase().compareTo(b.key.toLowerCase());
    }));
  }

  /// Zeitreihe: Tage bei 7/30 Tagen, sonst Monate.
  List<SeriesPoint> get series {
    final byMonth = period == Period.year || period == Period.all;
    final buckets = <DateTime>[];
    if (byMonth) {
      final first = period == Period.year
          ? DateTime(now.year, now.month - 11)
          : (brews.isEmpty ? DateTime(now.year, now.month) : DateTime(brews.first.brewedAt.year, brews.first.brewedAt.month));
      for (var d = first; !d.isAfter(now); d = DateTime(d.year, d.month + 1)) {
        buckets.add(d);
      }
    } else {
      for (var i = period.days! - 1; i >= 0; i--) {
        final d = _dayStart(now).subtract(Duration(days: i));
        buckets.add(DateTime(d.year, d.month, d.day));
      }
    }
    DateTime key(DateTime d) => byMonth ? DateTime(d.year, d.month) : _dayStart(d);
    final grouped = groupBy(brews, (Brew b) => key(b.brewedAt));
    final months = l10n.insightsMonthsShort.split(',');
    return [
      for (final d in buckets)
        () {
          final list = grouped[d] ?? const <Brew>[];
          final rated = list.where((b) => b.rating > 0).toList();
          return SeriesPoint(
            d,
            byMonth ? months[d.month - 1] : l10n.insightsDayLabel('${d.day}', '${d.month}'),
            list.length,
            list.fold(0, (s, b) => s + b.doseG),
            rated.isEmpty ? 0 : rated.fold<double>(0, (s, b) => s + b.rating) / rated.length,
          );
        }(),
    ];
  }

  List<RankedCoffee> topCoffees({int limit = 5}) {
    final grouped = groupBy(brews.where((b) => b.rating > 0), (Brew b) => b.coffeeId);
    final list = <RankedCoffee>[];
    grouped.forEach((id, list_) {
      final c = coffees[id];
      if (c == null) return;
      list.add(RankedCoffee(c, list_.fold<double>(0, (s, b) => s + b.rating) / list_.length, list_.length));
    });
    list.sort((a, b) {
      final r = b.avgRating.compareTo(a.avgRating);
      if (r != 0) return r;
      final n = b.brews.compareTo(a.brews);
      return n != 0 ? n : a.coffee.name.toLowerCase().compareTo(b.coffee.name.toLowerCase());
    });
    return list.take(limit).toList();
  }

  /// Parameter der höchstbewerteten Brühungen einer Sorte (Top 3, über den
  /// gesamten Bestand – unabhängig vom Zeitraum).
  static SweetSpot? sweetSpot(List<Brew> allBrews, String coffeeId) {
    final rated = allBrews.where((b) => b.coffeeId == coffeeId && b.rating > 0).toList()
      ..sort((a, b) {
        final r = b.rating.compareTo(a.rating);
        return r != 0 ? r : b.brewedAt.compareTo(a.brewedAt); // bei Gleichstand die neuesten
      });
    if (rated.isEmpty) return null;
    final best = rated.first.rating;
    final top = rated.where((b) => b.rating >= best - 0.5).take(3).toList();
    double? avg(Iterable<double?> v) {
      final n = v.whereType<double>().where((e) => e > 0).toList();
      return n.isEmpty ? null : n.reduce((a, b) => a + b) / n.length;
    }

    String? mode(Iterable<String> v) {
      final m = <String, int>{};
      for (final s in v.where((e) => e.isNotEmpty)) {
        m[s] = (m[s] ?? 0) + 1;
      }
      return m.isEmpty ? null : m.entries.reduce((a, b) => b.value > a.value ? b : a).key;
    }

    final methods = _shares(top.map((b) => b.method));
    return SweetSpot(
      basedOn: top.length,
      tempC: avg(top.map((b) => b.waterTempC)),
      ratio: avg(top.map((b) => b.ratio)),
      grindSetting: mode(top.map((b) => b.grindSetting)),
      grinder: mode(top.map((b) => b.grinder)),
      method: methods.firstOrNull?.key,
      rating: top.fold<double>(0, (s, b) => s + b.rating) / top.length,
    );
  }
}
