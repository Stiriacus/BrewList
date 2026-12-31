import '../../data/models/brew.dart';
import '../../data/models/enums.dart';

/// Filter des Brüh-Logs. Ein Tag zählt immer ganz, [to] eingeschlossen.
class BrewFilter {
  const BrewFilter({this.query = '', this.coffeeId, this.method, this.minRating = 0, this.from, this.to});
  final String query;
  final String? coffeeId;
  final BrewMethod? method;
  final double minRating;
  final DateTime? from;
  final DateTime? to;

  /// [text] liefert zusätzliche Suchtexte einer Brühung (Sorte, Rezept, Geräte).
  List<Brew> apply(Iterable<Brew> brews, {required Iterable<String> Function(Brew) text}) {
    final words = query.trim().toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final start = from == null ? null : DateTime(from!.year, from!.month, from!.day);
    final end = to == null ? null : DateTime(to!.year, to!.month, to!.day + 1);
    return brews.where((b) {
      if (coffeeId != null && b.coffeeId != coffeeId) return false;
      if (method != null && b.method != method) return false;
      if (minRating > 0 && b.rating < minRating) return false;
      if (start != null && b.brewedAt.isBefore(start)) return false;
      if (end != null && !b.brewedAt.isBefore(end)) return false;
      if (words.isEmpty) return true;
      final hay = [b.notes, b.grindLabel, b.method.label, ...text(b)].join(' ').toLowerCase();
      return words.every(hay.contains);
    }).toList();
  }
}
