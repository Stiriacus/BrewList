import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;

import '../../data/models/bag.dart';
import '../../data/models/brew.dart';
import '../../data/models/coffee.dart';
import '../../data/models/enums.dart';
import '../../data/models/recipe.dart';
import '../../data/repository.dart';

/// Legt fehlende Preset-Rezepte aus `assets/data/recipes.json` wieder an.
Future<int> restorePresetRecipes(BrewListRepository repo, List<Recipe> existing) async {
  final raw = jsonDecode(await rootBundle.loadString('assets/data/recipes.json')) as List;
  var created = 0;
  for (final e in raw) {
    final r = Recipe.fromJson({...Map<String, dynamic>.from(e as Map), 'is_preset': true});
    if (existing.any((x) => x.name == r.name)) continue;
    await repo.saveRecipe(r);
    created++;
  }
  return created;
}

/// Beispieldaten zum Ausprobieren: 6 Sorten und ~40 Brühungen der letzten Wochen.
Future<void> loadDemoData(BrewListRepository repo, List<Recipe> recipes) async {
  final now = DateTime.now();
  final rnd = Random(42);
  final specs = [
    ('Äthiopien Yirgacheffe Kochere', 'Äthiopien', 'Yirgacheffe', '1950m', Process.washed, RoastLevel.light, ['Jasmin', 'Bergamotte', 'Pfirsich'], 14.9, 12, CoffeeStatus.active, true),
    ('Kolumbien Huila', 'Kolumbien', 'Huila', '1700m', Process.washed, RoastLevel.medium, ['Milchschokolade', 'Karamell'], 13.8, 20, CoffeeStatus.active, false),
    ('Kenia Nyeri', 'Kenia', 'Nyeri', '1800m', Process.washed, RoastLevel.light, ['Schwarze Johannisbeere', 'Zitrus'], 16.5, 8, CoffeeStatus.stock, false),
    ('Guatemala Antigua', 'Guatemala', 'Antigua', '1500m', Process.washed, RoastLevel.medium, ['Kakao', 'Mandel', 'Würzig'], 15.2, 110, CoffeeStatus.active, false),
    ('Hausmischung Espresso', 'Brasilien', 'Sul de Minas', '1100m', Process.natural, RoastLevel.dark, ['Dunkle Schokolade', 'Nuss'], 11.9, 30, CoffeeStatus.active, true),
    ('Costa Rica Tarrazú', 'Costa Rica', 'Tarrazú', '1700m', Process.honey, RoastLevel.medium, ['Honig', 'Rote Beeren'], 14.5, 55, CoffeeStatus.empty, false),
  ];

  final coffees = <Coffee>[];
  for (final s in specs) {
    coffees.add(await repo.saveCoffee(Coffee(
      name: s.$1,
      originCountry: s.$2,
      originRegion: s.$3,
      altitude: s.$4,
      process: s.$5,
      roastLevel: s.$6,
      tastingNotes: s.$7,
      isFavorite: s.$11,
    ), firstBag: Bag(
      priceEur: s.$8,
      remainingG: s.$10 == CoffeeStatus.empty ? 0 : 250,
      roastDate: now.subtract(Duration(days: s.$9)),
      purchaseDate: now.subtract(Duration(days: max(0, s.$9 - 4))),
      status: s.$10,
    )));
  }

  Recipe? byMethod(BrewMethod m) => recipes.where((r) => r.method == m).firstOrNull;
  final filterCoffees = [coffees[0], coffees[1], coffees[3], coffees[5]];
  for (var i = 0; i < 40; i++) {
    final espresso = i % 4 == 0;
    final c = espresso ? coffees[4] : filterCoffees[i % filterCoffees.length];
    final method = espresso ? BrewMethod.espresso : (i % 5 == 1 ? BrewMethod.aeropress : (i % 7 == 2 ? BrewMethod.chemex : BrewMethod.v60));
    final dose = espresso ? 18.0 : (method == BrewMethod.chemex ? 30.0 : 15.0 + rnd.nextInt(3));
    final ratio = espresso ? 2.0 + rnd.nextInt(3) * 0.1 : 15.5 + rnd.nextInt(3) * 0.5;
    final base = c.roastLevel == RoastLevel.light ? 4 : 3;
    await repo.saveBrew(Brew(
      coffeeId: c.id,
      bagId: c.bag?.id,
      recipeId: byMethod(method)?.id,
      brewedAt: now.subtract(Duration(days: (i * 1.4).round(), hours: rnd.nextInt(10))),
      method: method,
      doseG: dose,
      waterG: (dose * ratio).roundToDouble(),
      waterTempC: espresso ? 93 : 92 + rnd.nextInt(5).toDouble(),
      grinder: espresso ? 'Niche Zero' : 'Comandante C40',
      grindSetting: espresso ? '${12 + rnd.nextInt(3)}' : '${20 + rnd.nextInt(5)} Klicks',
      brewTimeSec: espresso ? 26 + rnd.nextInt(6) : 150 + rnd.nextInt(60),
      rating: (3 + rnd.nextInt(5) * 0.5).clamp(1, 5).toDouble(),
      acidity: espresso ? 2 : base + rnd.nextInt(2) - (c.roastLevel == RoastLevel.medium ? 1 : 0),
      sweetness: 3 + rnd.nextInt(3),
      body: espresso ? 5 : 2 + rnd.nextInt(3),
      bitterness: espresso ? 3 + rnd.nextInt(2) : 1 + rnd.nextInt(2),
      aroma: 3 + rnd.nextInt(3),
      notes: i % 3 == 0 ? 'Etwas feiner mahlen probieren.' : '',
    ));
  }
}
