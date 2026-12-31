import 'package:brewlist/core/inventory.dart';
import 'package:brewlist/data/models/bag.dart';
import 'package:brewlist/data/models/coffee.dart';
import 'package:brewlist/data/models/enums.dart';
import 'package:brewlist/data/repository.dart';
import 'package:flutter_test/flutter_test.dart';

Coffee coffee(String id, {double remaining = 250, CoffeeStatus status = CoffeeStatus.active, DateTime? roast}) =>
    Coffee(id: id, name: id, bags: [Bag(id: '$id-1', coffeeId: id, remainingG: remaining, status: status, roastDate: roast)]);

void main() {
  group('Packungen einer Sorte', () {
    Bag bag(String id, double remaining, {CoffeeStatus status = CoffeeStatus.active, DateTime? roast}) =>
        Bag(id: id, coffeeId: 'a', remainingG: remaining, status: status, roastDate: roast);

    test('offene vor verschlossener, danach älteste Röstung zuerst', () {
      final stock = bag('s', 250, status: CoffeeStatus.stock, roast: DateTime(2026));
      final newer = bag('n', 100, roast: DateTime(2026, 12));
      final older = bag('o', 100, roast: DateTime(2026, 11));
      expect(Bag.pick([stock, newer, older])!.id, 'o');
      expect(Bag.pick([bag('x', 0), stock])!.id, 's');
      expect(Bag.pick([bag('x', 0)])!.id, 'x');
      expect(Bag.pick(const []), isNull);
    });

    test('Sorte zeigt die aktuelle oder die gewählte Packung', () {
      final open = bag('o', 40);
      final stock = bag('s', 250, status: CoffeeStatus.stock);
      final old = bag('e', 0, status: CoffeeStatus.empty);
      final c = Coffee(id: 'a', name: 'a', bags: [stock, open, old]);
      expect((c.remainingG, c.status), (40, CoffeeStatus.active));
      expect(c.totalRemainingG, 290);
      expect((c.focus(stock).remainingG, c.focus(stock).status), (250, CoffeeStatus.stock));
      expect(const Coffee(name: 'x').status, CoffeeStatus.empty);
    });

    test('joinBags ordnet Packungen ihren Sorten zu', () {
      final list = joinBags(const [Coffee(id: 'a', name: 'A'), Coffee(id: 'b', name: 'B')], [bag('o', 40)]);
      expect(list.first.bags.single.id, 'o');
      expect(list.last.bags, isEmpty);
    });
  });

  group('Füllstand (zweistufig)', () {
    test('ok / knapp / leer', () {
      expect(coffee('a', remaining: 120).stockLevel, StockLevel.ok);
      expect(coffee('a', remaining: 45).stockLevel, StockLevel.ok);
      expect(coffee('a', remaining: 39).stockLevel, StockLevel.low);
      expect(coffee('a', remaining: 0).stockLevel, StockLevel.out);
      // Kleine Packung: 20 % von 100 g = 20 g
      expect(const Coffee(name: 'x', bags: [Bag(sizeG: 100, remainingG: 25)]).stockLevel, StockLevel.ok);
      expect(const Coffee(name: 'x', bags: [Bag(sizeG: 100, remainingG: 15)]).stockLevel, StockLevel.low);
    });
  });

  group('Röstfrische-Warnung', () {
    final now = DateTime(2026, 12, 27, 10);

    test('Warnung erst nach mehr als 90 Tagen', () {
      expect(Freshness.needsWarning(coffee('a', roast: now.subtract(const Duration(days: 90))), now: now), isFalse);
      expect(Freshness.needsWarning(coffee('a', roast: now.subtract(const Duration(days: 91))), now: now), isTrue);
    });

    test('gilt für aktive und vorrätige, nicht für leere Packungen', () {
      final old = now.subtract(const Duration(days: 120));
      expect(Freshness.needsWarning(coffee('a', roast: old, status: CoffeeStatus.stock), now: now), isTrue);
      expect(Freshness.needsWarning(coffee('a', roast: old, status: CoffeeStatus.empty), now: now), isFalse);
    });

    test('ohne Röstdatum keine Warnung', () {
      expect(Freshness.needsWarning(coffee('a'), now: now), isFalse);
      expect(Freshness.label(coffee('a'), now: now), 'Röstdatum unbekannt');
    });

    test('Röstalter-Text', () {
      expect(Freshness.label(coffee('a', roast: DateTime(2026, 12, 15, 22)), now: now), 'Geröstet vor 12 Tagen');
      expect(Freshness.label(coffee('a', roast: DateTime(2026, 12, 26)), now: now), 'Geröstet vor 1 Tag');
      expect(Freshness.label(coffee('a', roast: DateTime(2026, 12, 27)), now: now), 'Heute geröstet');
    });
  });
}
