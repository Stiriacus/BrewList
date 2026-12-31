import 'package:brewlist/data/models/bag.dart';
import 'package:brewlist/data/models/brew.dart';
import 'package:brewlist/data/models/coffee.dart';
import 'package:brewlist/data/models/enums.dart';
import 'package:brewlist/features/analytics/analytics_calc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 27, 12);
  final coffees = {
    'eth': Coffee(
      id: 'eth',
      name: 'Äthiopien',
      originCountry: 'Äthiopien',
      tastingNotes: const ['Jasmin', 'Pfirsich'],
      bags: [Bag(priceEur: 15, sizeG: 250, purchaseDate: now.subtract(const Duration(days: 3)))],
    ),
    'bra': Coffee(
      id: 'bra',
      name: 'Brasilien',
      originCountry: 'Brasilien',
      tastingNotes: const ['Nuss', 'Schokolade'],
      bags: [Bag(priceEur: 10, sizeG: 500, purchaseDate: now.subtract(const Duration(days: 60)))],
    ),
  };

  Brew brew(String coffee, int daysAgo, {double dose = 15, double rating = 4, BrewMethod m = BrewMethod.v60, double water = 250, double? temp = 93, String grind = '22'}) =>
      Brew(
        coffeeId: coffee,
        brewedAt: now.subtract(Duration(days: daysAgo)),
        doseG: dose,
        waterG: water,
        rating: rating,
        method: m,
        waterTempC: temp,
        grindSetting: grind,
      );

  final brews = [
    brew('eth', 0, rating: 4.5),
    brew('eth', 1, rating: 5, temp: 94, grind: '20'),
    brew('eth', 2, rating: 3),
    brew('bra', 3, dose: 18, water: 36, m: BrewMethod.espresso, rating: 4),
    brew('bra', 40, dose: 18, water: 36, m: BrewMethod.espresso, rating: 2),
  ];

  test('Zeitraum-Filter', () {
    expect(Analytics(brews: brews, coffees: coffees, period: Period.week, now: now).brewCount, 4);
    expect(Analytics(brews: brews, coffees: coffees, period: Period.month, now: now).brewCount, 4);
    expect(Analytics(brews: brews, coffees: coffees, period: Period.year, now: now).brewCount, 5);
    expect(Analytics(brews: brews, coffees: coffees, period: Period.all, now: now).brewCount, 5);
  });

  test('KPIs: Gramm, Ø Tageskonsum, Ø Bewertung', () {
    final a = Analytics(brews: brews, coffees: coffees, period: Period.week, now: now);
    expect(a.gramsUsed, 63);
    expect(a.avgPerDay, closeTo(4 / 7, 1e-9));
    expect(a.avgRating, closeTo((4.5 + 5 + 3 + 4) / 4, 1e-9));
  });

  test('„Gesamt“ rechnet Tage seit der ersten Brühung', () {
    final a = Analytics(brews: brews, coffees: coffees, period: Period.all, now: now);
    expect(a.days, 41);
  });

  test('„1 Jahr“ teilt nicht durch 365, wenn die Daten erst 41 Tage alt sind', () {
    final a = Analytics(brews: brews, coffees: coffees, period: Period.year, now: now);
    expect(a.days, 41);
    expect(a.avgPerDay, closeTo(5 / 41, 1e-9));
    expect(Analytics(brews: brews, coffees: coffees, period: Period.week, now: now).days, 7);
  });

  test('Gleichstand wird alphabetisch sortiert (stabile Reihenfolge)', () {
    final tie = [brew('eth', 0), brew('bra', 1, m: BrewMethod.espresso)];
    final a = Analytics(brews: tie, coffees: coffees, period: Period.week, now: now);
    expect(a.methodShares.map((s) => s.key), [BrewMethod.espresso, BrewMethod.v60]);
    expect(a.originShares.map((s) => s.key), ['Äthiopien', 'Brasilien'].reversed.toList()..sort());
  });

  test('Kosten: Ø Preis pro Tasse aus Dosis × Preis/g, Ausgaben nach Kaufdatum', () {
    final a = Analytics(brews: brews, coffees: coffees, period: Period.week, now: now);
    // 3 × 15 g × 0,06 €/g + 18 g × 0,02 €/g = 2,70 + 0,36
    expect(a.consumptionCost, closeTo(3.06, 1e-9));
    expect(a.avgCostPerCup, closeTo(3.06 / 4, 1e-9));
    expect(a.spend, 15);
    expect(Analytics(brews: brews, coffees: coffees, period: Period.year, now: now).spend, 25);
  });

  test('Kosten rechnen mit der verwendeten Packung, Ausgaben mit allen', () {
    final c = {
      'x': Coffee(id: 'x', name: 'X', bags: [
        Bag(id: 'alt', priceEur: 10, sizeG: 100, status: CoffeeStatus.empty, purchaseDate: now),
        Bag(id: 'neu', priceEur: 20, sizeG: 100, purchaseDate: now),
      ]),
    };
    final a = Analytics(
      brews: [Brew(coffeeId: 'x', bagId: 'alt', brewedAt: now, doseG: 10), Brew(coffeeId: 'x', brewedAt: now, doseG: 10)],
      coffees: c,
      period: Period.week,
      now: now,
    );
    expect(a.consumptionCost, closeTo(1 + 2, 1e-9));
    expect(a.spend, 30);
  });

  test('Lieblings-Methode und Verteilungen', () {
    final a = Analytics(brews: brews, coffees: coffees, period: Period.week, now: now);
    expect(a.favoriteMethod!.key, BrewMethod.v60);
    expect(a.favoriteMethod!.fraction, 0.75);
    expect(a.originShares.first.key, 'Äthiopien');
    expect(a.originShares.map((s) => s.count), [3, 1]);
  });

  test('Aromen gewichtet nach Anzahl Brühungen', () {
    final w = Analytics(brews: brews, coffees: coffees, period: Period.week, now: now).aromaWeights;
    expect(w['Jasmin'], 3);
    expect(w['Nuss'], 1);
    expect(w.keys.first, anyOf('Jasmin', 'Pfirsich'));
  });

  test('Zeitreihe: 7 Tages-Buckets bzw. 12 Monate', () {
    final week = Analytics(brews: brews, coffees: coffees, period: Period.week, now: now).series;
    expect(week, hasLength(7));
    expect(week.last.cups, 1);
    expect(week.fold<int>(0, (s, p) => s + p.cups), 4);
    final year = Analytics(brews: brews, coffees: coffees, period: Period.year, now: now).series;
    expect(year, hasLength(12));
    expect(year.fold<int>(0, (s, p) => s + p.cups), 5);
  });

  test('Top-Sorten nach Ø Bewertung', () {
    final top = Analytics(brews: brews, coffees: coffees, period: Period.all, now: now).topCoffees();
    expect(top.first.coffee.id, 'eth');
    expect(top.first.avgRating, closeTo(12.5 / 3, 1e-9));
    expect(top.last.coffee.id, 'bra');
  });

  test('Sweet-Spot: Parameter der bestbewerteten Brühungen', () {
    final s = Analytics.sweetSpot(brews, 'eth')!;
    expect(s.basedOn, 2, reason: '5 ★ und 4,5 ★ liegen innerhalb von 0,5 ★');
    expect(s.tempC, 93.5);
    expect(s.ratio, closeTo(250 / 15, 1e-9));
    expect(s.method, BrewMethod.v60);
    expect(Analytics.sweetSpot(brews, 'unknown'), isNull);
  });

  test('Leere Daten liefern neutrale Werte', () {
    final a = Analytics(brews: const [], coffees: coffees, period: Period.month, now: now);
    expect(a.brewCount, 0);
    expect(a.avgRating, 0);
    expect(a.avgCostPerCup, isNull);
    expect(a.favoriteMethod, isNull);
    expect(a.series, hasLength(30));
  });
}
