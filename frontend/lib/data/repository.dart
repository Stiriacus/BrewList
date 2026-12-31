import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:pocketbase/pocketbase.dart';

import 'models/bag.dart';
import 'models/brew.dart';
import 'models/coffee.dart';
import 'models/enums.dart';
import 'models/equipment.dart';
import 'models/json_utils.dart';
import 'models/recipe.dart';
import 'models/roaster.dart';
import 'models/shopping_item.dart';
import 'models/stock_adjustment.dart';
import 'pb_client.dart';

// ------------------------------------------------------------------ Streams

final _coffeeRecordsProvider = StreamProvider<List<Coffee>>(
  (ref) => watchCollection(ref.watch(pbProvider), 'coffees', Coffee.fromJson, sort: '-created'),
);

final bagsProvider = StreamProvider<List<Bag>>(
  (ref) => watchCollection(ref.watch(pbProvider), 'bags', Bag.fromJson, sort: '-created'),
);

/// Sorten mit ihren Packungen.
final coffeesProvider = Provider<AsyncValue<List<Coffee>>>((ref) {
  final coffees = ref.watch(_coffeeRecordsProvider);
  final bags = ref.watch(bagsProvider);
  final (c, b) = (coffees.value, bags.value);
  if (c != null && b != null) return AsyncData(joinBags(c, b));
  final failed = c == null && coffees.hasError ? coffees : bags;
  if (failed.hasError) return AsyncError(failed.error!, failed.stackTrace ?? StackTrace.empty);
  return const AsyncLoading();
});

List<Coffee> joinBags(List<Coffee> coffees, List<Bag> bags) {
  final byCoffee = groupBy(bags, (Bag b) => b.coffeeId);
  return [for (final c in coffees) c.withBags(byCoffee[c.id] ?? const [])];
}

final brewsProvider = StreamProvider<List<Brew>>(
  (ref) => watchCollection(ref.watch(pbProvider), 'brews', Brew.fromJson, sort: '-brewed_at'),
);

final recipesProvider = StreamProvider<List<Recipe>>(
  (ref) => watchCollection(ref.watch(pbProvider), 'recipes', Recipe.fromJson, sort: '-is_preset,name'),
);

final roastersProvider = StreamProvider<List<Roaster>>(
  (ref) => watchCollection(ref.watch(pbProvider), 'roasters', Roaster.fromJson, sort: 'name'),
);

final shoppingProvider = StreamProvider<List<ShoppingItem>>(
  (ref) => watchCollection(ref.watch(pbProvider), 'shopping_list', ShoppingItem.fromJson, sort: 'is_checked,-created'),
);

final stockAdjustmentsProvider = StreamProvider<List<StockAdjustment>>(
  (ref) => watchCollection(ref.watch(pbProvider), 'stock_adjustments', StockAdjustment.fromJson, sort: '-adjusted_at'),
);

final equipmentProvider = StreamProvider<List<Equipment>>(
  (ref) => watchCollection(ref.watch(pbProvider), 'equipment', Equipment.fromJson, sort: 'type,name'),
);

final _maintenanceTasksProvider = StreamProvider<List<MaintenanceTask>>(
  (ref) => watchCollection(ref.watch(pbProvider), 'maintenance', MaintenanceTask.fromJson, sort: 'created'),
);

/// Stand aller Wartungsaufgaben.
final maintenanceProvider = Provider<List<MaintenanceState>>((ref) {
  final equipment = {for (final e in ref.watch(equipmentProvider).value ?? const <Equipment>[]) e.id: e};
  final brews = ref.watch(brewsProvider).value ?? const <Brew>[];
  return [
    for (final t in ref.watch(_maintenanceTasksProvider).value ?? const <MaintenanceTask>[])
      if (equipment[t.equipmentId] case final e?) MaintenanceState.of(t, e, brews),
  ];
});

final coffeeMapProvider = Provider<Map<String, Coffee>>(
  (ref) => {for (final c in ref.watch(coffeesProvider).value ?? const <Coffee>[]) c.id: c},
);

final recipeMapProvider = Provider<Map<String, Recipe>>(
  (ref) => {for (final r in ref.watch(recipesProvider).value ?? const <Recipe>[]) r.id: r},
);

final roasterMapProvider = Provider<Map<String, Roaster>>(
  (ref) => {for (final r in ref.watch(roastersProvider).value ?? const <Roaster>[]) r.id: r},
);

final repositoryProvider = Provider<BrewListRepository>((ref) => BrewListRepository(ref));

/// Ein hochzuladendes, bereits komprimiertes Bild.
class UploadImage {
  const UploadImage(this.bytes, this.filename);
  final Uint8List bytes;
  final String filename;
}

/// Ergebnis beim Speichern einer Brühung (für Hinweise in der UI).
class BrewSaveResult {
  const BrewSaveResult(this.brew, this.depleted);
  final Brew brew;

  /// Packung, die durch diese Brühung aufgebraucht wurde.
  final Bag? depleted;
}

/// CRUD und Fachlogik über PocketBase.
class BrewListRepository {
  BrewListRepository(this._ref);
  final Ref _ref;

  PocketBase get _pb => _ref.read(pbProvider);

  // ---- Direkt vom Server lesen (unabhängig davon, ob die Streams schon geladen sind)

  Future<List<T>> _fetch<T>(String col, T Function(Map<String, dynamic>) fromJson, {String? sort}) async {
    final records = await _pb.collection(col).getFullList(sort: sort, batch: 500);
    return [for (final r in records) fromJson(r.toJson())];
  }

  Future<List<Coffee>> fetchCoffees() async {
    final (coffees, bags) = await (
      _fetch('coffees', Coffee.fromJson, sort: '-created'),
      _fetch('bags', Bag.fromJson, sort: '-created'),
    ).wait;
    return joinBags(coffees, bags);
  }

  Future<List<Brew>> fetchBrews() => _fetch('brews', Brew.fromJson, sort: '-brewed_at');
  Future<List<Recipe>> fetchRecipes() => _fetch('recipes', Recipe.fromJson, sort: '-is_preset,name');
  Future<List<Roaster>> fetchRoasters() => _fetch('roasters', Roaster.fromJson, sort: 'name');
  Future<List<ShoppingItem>> fetchShopping() => _fetch('shopping_list', ShoppingItem.fromJson, sort: 'is_checked,-created');

  Future<Map<String, dynamic>> _create(String col, Map<String, dynamic> body, {UploadImage? image}) async {
    var rec = await _pb.collection(col).create(body: body);
    if (image != null) {
      rec = await _pb.collection(col).update(rec.id, files: [_file(image)]);
    }
    requestReload(col);
    return rec.toJson();
  }

  Future<Map<String, dynamic>> _update(String col, String id, Map<String, dynamic> body,
      {UploadImage? image, bool removeImage = false}) async {
    var rec = await _pb.collection(col).update(id, body: {...body, if (removeImage) 'image': null});
    if (image != null) {
      rec = await _pb.collection(col).update(id, files: [_file(image)]);
    }
    requestReload(col);
    return rec.toJson();
  }

  Future<void> _delete(String col, String id) async {
    await _pb.collection(col).delete(id);
    requestReload(col);
  }

  http.MultipartFile _file(UploadImage img) =>
      http.MultipartFile.fromBytes('image', img.bytes, filename: img.filename);

  // ---------------------------------------------------------------- Kaffee

  /// Speichert die Stammdaten einer Sorte; [firstBag] legt dazu eine Packung an.
  Future<Coffee> saveCoffee(Coffee c, {Bag? firstBag, UploadImage? image, bool removeImage = false}) async {
    final json = c.id.isEmpty
        ? await _create('coffees', c.toJson(), image: image)
        : await _update('coffees', c.id, c.toJson(), image: image, removeImage: removeImage);
    final saved = Coffee.fromJson(json);
    if (firstBag == null) return saved.withBags(c.bags);
    return saved.withBags([await saveBag(firstBag.copyWith(coffeeId: saved.id))]);
  }

  Future<void> deleteCoffee(Coffee c) async {
    await _delete('coffees', c.id);
    requestReload('bags');
    requestReload('brews');
  }

  Future<void> toggleFavorite(Coffee c) =>
      _update('coffees', c.id, {'is_favorite': !c.isFavorite});

  // --------------------------------------------------------------- Packungen

  Future<Bag> saveBag(Bag b) async =>
      Bag.fromJson(b.id.isEmpty ? await _create('bags', b.toJson()) : await _update('bags', b.id, b.toJson()));

  Future<void> deleteBag(Bag b) => _delete('bags', b.id);

  /// Status ändern; bei „leer“ setzt der Server den Rest auf 0 g.
  Future<void> setBagStatus(Bag b, CoffeeStatus s) => _update('bags', b.id, {'status': s.api});

  Future<void> setBagFrozen(Bag b, bool frozen) =>
      _update('bags', b.id, {'frozen_at': frozen ? dateToApi(DateTime.now()) : ''});

  /// Bestand ohne Brühung ändern; liefert die tatsächlich gebuchte Menge.
  Future<StockAdjustment> adjustStock(StockAdjustment a) async {
    final json = await _create('stock_adjustments', a.toJson());
    requestReload('bags');
    return StockAdjustment.fromJson(json);
  }

  /// Löscht die Änderung; der Server bucht die Menge zurück.
  Future<void> deleteAdjustment(StockAdjustment a) async {
    await _delete('stock_adjustments', a.id);
    requestReload('bags');
  }

  // ------------------------------------------------------------- Brühungen

  /// Speichert eine Brühung. Den Bestand der Packung bucht der Server.
  Future<BrewSaveResult> saveBrew(Brew brew) async {
    final json = brew.id.isEmpty
        ? await _create('brews', brew.toJson())
        : await _update('brews', brew.id, brew.toJson());
    requestReload('bags');
    final saved = Brew.fromJson(json);
    if (saved.bagId == null || brew.doseG <= 0) return BrewSaveResult(saved, null);
    final bag = Bag.fromJson((await _pb.collection('bags').getOne(saved.bagId!)).toJson());
    final depleted = bag.remainingG <= 0 && bag.status != CoffeeStatus.empty;
    return BrewSaveResult(saved, depleted ? bag : null);
  }

  /// Löscht eine Brühung; der Server bucht die abgezogene Menge zurück.
  Future<void> deleteBrew(Brew brew) async {
    await _delete('brews', brew.id);
    requestReload('bags');
  }

  /// Letzte Brühung einer Sorte (für „Letzte Parameter übernehmen“).
  Future<Brew?> lastBrewFor(String coffeeId) async {
    final res = await _pb.collection('brews').getList(
          page: 1,
          perPage: 1,
          sort: '-brewed_at',
          filter: _pb.filter('coffee_id = {:id}', {'id': coffeeId}),
          skipTotal: true,
        );
    return res.items.isEmpty ? null : Brew.fromJson(res.items.first.toJson());
  }

  // --------------------------------------------------------------- Rezepte

  Future<Recipe> saveRecipe(Recipe r) async {
    final json = r.id.isEmpty ? await _create('recipes', r.toJson()) : await _update('recipes', r.id, r.toJson());
    return Recipe.fromJson(json);
  }

  Future<void> deleteRecipe(Recipe r) => _delete('recipes', r.id);

  // ------------------------------------------------------------ Röstereien

  Future<Roaster> saveRoaster(Roaster r, {UploadImage? image, bool removeImage = false}) async {
    final json = r.id.isEmpty
        ? await _create('roasters', r.toJson(), image: image)
        : await _update('roasters', r.id, r.toJson(), image: image, removeImage: removeImage);
    return Roaster.fromJson(json);
  }

  Future<void> deleteRoaster(Roaster r) => _delete('roasters', r.id);

  // ------------------------------------------------------- Geräte, Wartung

  Future<Equipment> saveEquipment(Equipment e) async => Equipment.fromJson(
      e.id.isEmpty ? await _create('equipment', e.toJson()) : await _update('equipment', e.id, e.toJson()));

  Future<void> deleteEquipment(Equipment e) async {
    await _delete('equipment', e.id);
    requestReload('maintenance');
    requestReload('brews');
  }

  Future<void> saveTask(MaintenanceTask t) =>
      t.id.isEmpty ? _create('maintenance', t.toJson()) : _update('maintenance', t.id, t.toJson());

  Future<void> completeTask(MaintenanceTask t) =>
      _update('maintenance', t.id, {'last_done_at': dateToApi(DateTime.now())});

  Future<void> deleteTask(MaintenanceTask t) => _delete('maintenance', t.id);

  // --------------------------------------------------------- Einkaufsliste

  Future<void> addToShoppingList(Coffee c, {String notes = ''}) => _create('shopping_list', ShoppingItem(
        coffeeName: c.name,
        roasterName: c.roasterName,
        coffeeId: c.id,
        targetSizeG: c.bagSizeG > 0 ? c.bagSizeG : 250,
        notes: notes,
      ).toJson());

  Future<void> saveShoppingItem(ShoppingItem i) =>
      i.id.isEmpty ? _create('shopping_list', i.toJson()) : _update('shopping_list', i.id, i.toJson());

  Future<void> toggleShoppingItem(ShoppingItem i) =>
      _update('shopping_list', i.id, {'is_checked': !i.isChecked});

  Future<void> deleteShoppingItem(ShoppingItem i) => _delete('shopping_list', i.id);

  /// Übernimmt einen Einkaufslisten-Eintrag als neue Packung (Vorrat) der
  /// verknüpften Sorte. Ohne Verknüpfung wird die Sorte neu angelegt.
  Future<Coffee> shoppingItemToStock(ShoppingItem i, {double? priceEur, DateTime? roastDate}) async {
    final source = i.coffeeId == null ? null : _ref.read(coffeeMapProvider)[i.coffeeId];
    final bag = Bag(
      coffeeId: source?.id ?? '',
      sizeG: i.targetSizeG,
      remainingG: i.targetSizeG,
      status: CoffeeStatus.stock,
      purchaseDate: DateTime.now(),
      roastDate: roastDate,
      priceEur: priceEur,
    );
    final Coffee coffee;
    if (source == null) {
      coffee = await saveCoffee(Coffee(name: i.coffeeName, roasterName: i.roasterName), firstBag: bag);
    } else {
      coffee = source.withBags([...source.bags, await saveBag(bag)]);
    }
    await deleteShoppingItem(i);
    return coffee;
  }
}
