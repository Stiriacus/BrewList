import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/brew.dart';
import '../../data/repository.dart';

/// Kennzahlen einer Sorte aus allen ihren Brühungen.
class CoffeeStats {
  const CoffeeStats({
    this.brewCount = 0,
    this.avgRating = 0,
    this.acidity = 0,
    this.sweetness = 0,
    this.body = 0,
    this.bitterness = 0,
    this.aroma = 0,
    this.lastBrew,
  });

  final int brewCount;
  final double avgRating;
  final double acidity;
  final double sweetness;
  final double body;
  final double bitterness;
  final double aroma;
  final Brew? lastBrew;

  bool get hasSensory => acidity + sweetness + body + bitterness + aroma > 0;

  static CoffeeStats of(Iterable<Brew> brews) {
    final list = brews.toList();
    if (list.isEmpty) return const CoffeeStats();
    final rated = list.where((b) => b.rating > 0).toList();
    final sens = list.where((b) => b.hasSensory).toList();
    double avg(int Function(Brew) f) =>
        sens.isEmpty ? 0 : sens.map(f).fold<int>(0, (a, b) => a + b) / sens.length;
    return CoffeeStats(
      brewCount: list.length,
      avgRating: rated.isEmpty ? 0 : rated.fold<double>(0, (a, b) => a + b.rating) / rated.length,
      acidity: avg((b) => b.acidity),
      sweetness: avg((b) => b.sweetness),
      body: avg((b) => b.body),
      bitterness: avg((b) => b.bitterness),
      aroma: avg((b) => b.aroma),
      lastBrew: list.reduce((a, b) => a.brewedAt.isAfter(b.brewedAt) ? a : b),
    );
  }
}

final coffeeStatsProvider = Provider<Map<String, CoffeeStats>>((ref) {
  final brews = ref.watch(brewsProvider).value ?? const <Brew>[];
  final byCoffee = <String, List<Brew>>{};
  for (final b in brews) {
    byCoffee.putIfAbsent(b.coffeeId, () => []).add(b);
  }
  return {for (final e in byCoffee.entries) e.key: CoffeeStats.of(e.value)};
});
