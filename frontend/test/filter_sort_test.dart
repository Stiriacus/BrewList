import 'package:brewlist/data/models/bag.dart';
import 'package:brewlist/data/models/brew.dart';
import 'package:brewlist/data/models/coffee.dart';
import 'package:brewlist/data/models/enums.dart';
import 'package:brewlist/features/brews/brew_filter.dart';
import 'package:brewlist/features/coffees/coffee_providers.dart';
import 'package:brewlist/features/coffees/coffee_sort.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Brüh-Log filtern', () {
    final brews = [
      Brew(id: '1', coffeeId: 'a', brewedAt: DateTime(2026, 12, 1), notes: 'Sehr fruchtig', rating: 4),
      Brew(id: '2', coffeeId: 'b', brewedAt: DateTime(2026, 12, 5, 23, 59), grinder: 'Comandante', method: BrewMethod.espresso),
      Brew(id: '3', coffeeId: 'a', brewedAt: DateTime(2026, 12, 6), rating: 3),
    ];
    String ids(BrewFilter f) => f.apply(brews, text: (b) => [b.coffeeId == 'a' ? 'Kenia Nyeri' : 'Hausmischung']).map((b) => b.id).join();

    test('Text: alle Wörter, Groß/Klein egal, auch in Sorte und Mühle', () {
      expect(ids(const BrewFilter(query: ' KENIA  frucht ')), '1');
      expect(ids(const BrewFilter(query: 'comandante espresso')), '2');
      expect(ids(const BrewFilter(query: 'kenia espresso')), '');
      expect(ids(const BrewFilter(query: '  ')), '123');
    });

    test('Zeitraum schließt beide Tage ganz ein', () {
      expect(ids(BrewFilter(from: DateTime(2026, 12, 1, 18), to: DateTime(2026, 12, 5))), '12');
      expect(ids(BrewFilter(from: DateTime(2026, 12, 6))), '3');
      expect(ids(BrewFilter(to: DateTime(2026, 12, 31), minRating: 3.5)), '1');
    });
  });

  group('Kaffeeliste sortieren', () {
    Coffee c(String id, {DateTime? roast, double left = 100, CoffeeStatus status = CoffeeStatus.active, bool fav = false}) =>
        Coffee(id: id, name: id, isFavorite: fav, bags: [Bag(id: 'b$id', roastDate: roast, remainingG: left, status: status)]);
    final list = [
      c('a', roast: DateTime(2026, 12, 1), left: 50),
      c('b', roast: DateTime(2026, 12, 20), left: 250, status: CoffeeStatus.stock),
      c('c', left: 80, fav: true),
    ];
    final stats = {'a': const CoffeeStats(avgRating: 3), 'b': const CoffeeStats(avgRating: 4.5)};
    String order(CoffeeSort s) => ([...list]..sort((x, y) => s.compare(x, y, stats))).map((e) => e.id).join();

    test('jede Reihenfolge, fehlende Werte hinten', () {
      expect(order(CoffeeSort.standard), 'cab');
      expect(order(CoffeeSort.name), 'abc');
      expect(order(CoffeeSort.roastNewest), 'bac');
      expect(order(CoffeeSort.roastOldest), 'abc');
      expect(order(CoffeeSort.rating), 'bac');
      expect(order(CoffeeSort.remaining), 'bca');
      expect(order(CoffeeSort.lastBrewed), order(CoffeeSort.standard));
      expect(CoffeeSort.fromName('unbekannt'), CoffeeSort.standard);
    });
  });
}
