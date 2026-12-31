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

  group('Trinkfenster und Einfrieren', () {
    final now = DateTime(2026, 12, 27, 10);
    DateTime ago(int d) => DateTime(2026, 12, 27 - d);
    Coffee c({required int roasted, RoastLevel? level, int? from, int? to, int? frozenSince, double frozenDays = 0}) => Coffee(
          name: 'x',
          roastLevel: level,
          peakFromDays: from,
          peakToDays: to,
          bags: [Bag(id: 'b', roastDate: ago(roasted), frozenAt: frozenSince == null ? null : ago(frozenSince), frozenDays: frozenDays)],
        );
    FreshStage stage(Coffee c) => Freshness.stageOf(c, now: now);

    test('Fenster nach Röstgrad, eigene Werte gehen vor', () {
      expect(stage(c(roasted: 9, level: RoastLevel.light)), FreshStage.resting);
      expect(stage(c(roasted: 9, level: RoastLevel.medium)), FreshStage.peak);
      expect(stage(c(roasted: 29, level: RoastLevel.dark)), FreshStage.fading);
      expect(stage(c(roasted: 9, level: RoastLevel.light, from: 5)), FreshStage.peak);
      expect(Freshness.window(c(roasted: 0, from: 60)), (60, 60));
      expect(Freshness.stage(c(roasted: 6), now: now), 'Ruht noch 1 Tag');
      expect(Freshness.stage(c(roasted: 35), now: now), 'Trinkfenster endet heute');
    });

    test('eingefrorene Zeit zählt nicht', () {
      final frozen = c(roasted: 120, frozenSince: 100);
      expect((Freshness.age(frozen, now: now), stage(frozen)), (20, FreshStage.frozen));
      expect(Freshness.needsWarning(frozen, now: now), isFalse);
      final thawed = c(roasted: 120, frozenDays: 100);
      expect((Freshness.age(thawed, now: now), stage(thawed)), (20, FreshStage.peak));
      expect(Freshness.label(thawed, now: now), 'Geröstet vor 120 Tagen');
    });

    test('eingefrorene Packung wird zuletzt verwendet', () {
      final frozen = Bag(id: 'f', roastDate: ago(50), frozenAt: ago(10));
      const stock = Bag(id: 's', status: CoffeeStatus.stock);
      expect(Bag.pick([frozen, stock])!.id, 's');
      expect(Bag.pick([frozen])!.id, 'f');
    });
  });
}
