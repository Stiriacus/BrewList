import 'package:brewlist/core/inventory.dart';
import 'package:brewlist/data/models/coffee.dart';
import 'package:brewlist/data/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

Coffee coffee(String id, {double remaining = 250, CoffeeStatus status = CoffeeStatus.active, DateTime? roast}) =>
    Coffee(id: id, name: id, bagSizeG: 250, remainingG: remaining, status: status, roastDate: roast);

void main() {
  group('Automatischer Bestandsabzug', () {
    test('Anlegen zieht die Dosis ab', () {
      final ch = Inventory.applyBrewChange(coffees: {'a': coffee('a')}, newCoffeeId: 'a', newDoseG: 18.5);
      expect(ch.single.remainingG, 231.5);
      expect(ch.single.depleted, isFalse);
    });

    test('Bearbeiten bucht nur die Differenz', () {
      final ch = Inventory.applyBrewChange(
        coffees: {'a': coffee('a', remaining: 200)},
        oldCoffeeId: 'a',
        oldDoseG: 15,
        newCoffeeId: 'a',
        newDoseG: 18,
      );
      expect(ch.single.remainingG, 197);
    });

    test('Löschen bucht die Dosis zurück', () {
      final ch = Inventory.applyBrewChange(coffees: {'a': coffee('a', remaining: 200)}, oldCoffeeId: 'a', oldDoseG: 15);
      expect(ch.single.remainingG, 215);
    });

    test('Sortenwechsel: alte Sorte bekommt zurück, neue wird belastet', () {
      final ch = Inventory.applyBrewChange(
        coffees: {'a': coffee('a', remaining: 100), 'b': coffee('b', remaining: 100)},
        oldCoffeeId: 'a',
        oldDoseG: 20,
        newCoffeeId: 'b',
        newDoseG: 20,
      );
      final byId = {for (final c in ch) c.coffeeId: c};
      expect(byId['a']!.remainingG, 120);
      expect(byId['b']!.remainingG, 80);
    });

    test('Bestand ≤ 0 wird auf 0 begrenzt und gemeldet', () {
      final ch = Inventory.applyBrewChange(coffees: {'a': coffee('a', remaining: 10)}, newCoffeeId: 'a', newDoseG: 18);
      expect(ch.single.remainingG, 0);
      expect(ch.single.depleted, isTrue);
    });

    test('exakt 0 g gilt ebenfalls als aufgebraucht', () {
      final ch = Inventory.applyBrewChange(coffees: {'a': coffee('a', remaining: 18)}, newCoffeeId: 'a', newDoseG: 18);
      expect(ch.single.depleted, isTrue);
    });

    test('Brühung aus dem Vorrat öffnet die Packung', () {
      final ch = Inventory.applyBrewChange(
        coffees: {'a': coffee('a', status: CoffeeStatus.stock)},
        newCoffeeId: 'a',
        newDoseG: 15,
      );
      expect(ch.single.status, CoffeeStatus.active);
    });

    test('Rückbuchung auf leere Packung macht sie wieder aktiv', () {
      final ch = Inventory.applyBrewChange(
        coffees: {'a': coffee('a', remaining: 0, status: CoffeeStatus.empty)},
        oldCoffeeId: 'a',
        oldDoseG: 15,
      );
      expect(ch.single.status, CoffeeStatus.active);
      expect(ch.single.remainingG, 15);
    });

    test('Zu große Dosis zieht nur den Restbestand ab und merkt sich die Menge', () {
      final r = Inventory.apply(coffees: {'a': coffee('a', remaining: 10)}, newCoffeeId: 'a', newDoseG: 15);
      expect(r.deductedG, 10);
      expect(r.changes.single.remainingG, 0);
      expect(r.changes.single.depleted, isTrue);
    });

    test('Löschen einer überzogenen Brühung erzeugt keinen Kaffee aus dem Nichts', () {
      final r = Inventory.apply(coffees: {'a': coffee('a', remaining: 0)}, oldCoffeeId: 'a', oldDeductedG: 10);
      expect(r.changes.single.remainingG, 10, reason: 'Ausgangsbestand war 10 g, nicht 15 g');
    });

    test('Symmetrie: anlegen → auf andere Sorte ändern → löschen ergibt den Ausgangsbestand', () {
      var coffees = {'a': coffee('a', remaining: 100), 'b': coffee('b', remaining: 12)};
      Map<String, Coffee> applyAll(Map<String, Coffee> cs, InventoryResult r) => {
            for (final e in cs.entries)
              e.key: () {
                final ch = r.changes.where((c) => c.coffeeId == e.key).firstOrNull;
                return ch == null ? e.value : e.value.copyWith(remainingG: ch.remainingG, status: ch.status);
              }(),
          };

      // 1) Anlegen auf A (18 g)
      final create = Inventory.apply(coffees: coffees, newCoffeeId: 'a', newDoseG: 18);
      coffees = applyAll(coffees, create);
      expect(coffees['a']!.remainingG, 82);
      // 2) Bearbeiten: Sorte B, 18 g (B hat nur 12 g)
      final edit = Inventory.apply(
        coffees: coffees,
        oldCoffeeId: 'a',
        oldDeductedG: create.deductedG,
        newCoffeeId: 'b',
        newDoseG: 18,
      );
      coffees = applyAll(coffees, edit);
      expect(coffees['a']!.remainingG, 100);
      expect(coffees['b']!.remainingG, 0);
      expect(edit.deductedG, 12);
      // 3) Löschen
      final del = Inventory.apply(coffees: coffees, oldCoffeeId: 'b', oldDeductedG: edit.deductedG);
      coffees = applyAll(coffees, del);
      expect(coffees['a']!.remainingG, 100);
      expect(coffees['b']!.remainingG, 12);
    });

    test('Bearbeiten ohne Änderung erzeugt keine Bestandsänderung', () {
      final r = Inventory.apply(
        coffees: {'a': coffee('a', remaining: 82)},
        oldCoffeeId: 'a',
        oldDeductedG: 18,
        newCoffeeId: 'a',
        newDoseG: 18,
      );
      expect(r.changes, isEmpty);
      expect(r.deductedG, 18);
    });

    test('unbekannte/gelöschte Sorte wird ignoriert', () {
      expect(Inventory.applyBrewChange(coffees: const {}, newCoffeeId: 'x', newDoseG: 15), isEmpty);
    });
  });

  group('Füllstand (zweistufig)', () {
    test('ok / knapp / leer', () {
      expect(coffee('a', remaining: 120).stockLevel, StockLevel.ok);
      expect(coffee('a', remaining: 45).stockLevel, StockLevel.ok);
      expect(coffee('a', remaining: 39).stockLevel, StockLevel.low);
      expect(coffee('a', remaining: 0).stockLevel, StockLevel.out);
      // Kleine Packung: 20 % von 100 g = 20 g
      expect(const Coffee(name: 'x', bagSizeG: 100, remainingG: 25).stockLevel, StockLevel.ok);
      expect(const Coffee(name: 'x', bagSizeG: 100, remainingG: 15).stockLevel, StockLevel.low);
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
