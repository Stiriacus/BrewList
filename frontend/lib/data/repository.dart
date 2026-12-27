import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:pocketbase/pocketbase.dart';

import '../core/inventory.dart';
import 'models/brew.dart';
import 'models/coffee.dart';
import 'models/enums.dart';
import 'models/recipe.dart';
import 'models/roaster.dart';
import 'models/shopping_item.dart';
import 'pb_client.dart';

// ------------------------------------------------------------------ Streams

final coffeesProvider = StreamProvider<List<Coffee>>(
  (ref) => watchCollection(ref.watch(pbProvider), 'coffees', Coffee.fromJson, sort: '-created'),
);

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

  /// Sorten, deren Bestand durch diese Brühung auf ≤ 0 g gefallen ist.
  final List<Coffee> depleted;
}

/// CRUD und Fachlogik über PocketBase.
class BrewListRepository {
  BrewListRepository(this._ref);
  final Ref _ref;

  PocketBase get _pb => _ref.read(pbProvider);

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

  Future<Coffee> saveCoffee(Coffee c, {UploadImage? image, bool removeImage = false}) async {
    final json = c.id.isEmpty
        ? await _create('coffees', c.toJson(), image: image)
        : await _update('coffees', c.id, c.toJson(), image: image, removeImage: removeImage);
    return Coffee.fromJson(json);
  }

  Future<void> deleteCoffee(Coffee c) => _delete('coffees', c.id);

  Future<void> toggleFavorite(Coffee c) =>
      _update('coffees', c.id, {'is_favorite': !c.isFavorite});

  /// Ungeöffnete Packung öffnen (Vorrat → Aktiv).
  Future<void> openBag(Coffee c) => _update('coffees', c.id, {'status': CoffeeStatus.active.api});

  Future<void> setStatus(Coffee c, CoffeeStatus s) =>
      _update('coffees', c.id, {'status': s.api, if (s == CoffeeStatus.empty) 'remaining_g': 0});

  // ------------------------------------------------------------- Brühungen

  /// Speichert eine Brühung und passt den Bestand der Sorte(n) automatisch an.
  Future<BrewSaveResult> saveBrew(Brew brew, {Brew? previous}) async {
    final json = brew.id.isEmpty
        ? await _create('brews', brew.toJson())
        : await _update('brews', brew.id, brew.toJson());
    final saved = Brew.fromJson(json);
    final depleted = await _applyStock(
      oldCoffeeId: previous?.coffeeId,
      oldDoseG: previous?.doseG ?? 0,
      newCoffeeId: saved.coffeeId,
      newDoseG: saved.doseG,
    );
    return BrewSaveResult(saved, depleted);
  }

  /// Löscht eine Brühung und bucht die Dosis zurück in den Bestand.
  Future<void> deleteBrew(Brew brew) async {
    await _delete('brews', brew.id);
    await _applyStock(oldCoffeeId: brew.coffeeId, oldDoseG: brew.doseG);
  }

  Future<List<Coffee>> _applyStock({
    String? oldCoffeeId,
    double oldDoseG = 0,
    String? newCoffeeId,
    double newDoseG = 0,
  }) async {
    // Immer den aktuellen Serverstand lesen, damit parallele Geräte nichts überschreiben.
    final ids = {oldCoffeeId, newCoffeeId}.whereType<String>().where((e) => e.isNotEmpty);
    final coffees = <String, Coffee>{};
    for (final id in ids) {
      try {
        coffees[id] = Coffee.fromJson((await _pb.collection('coffees').getOne(id)).toJson());
      } on ClientException catch (_) {
        // Sorte gelöscht – nichts zu tun.
      }
    }
    final changes = Inventory.applyBrewChange(
      coffees: coffees,
      oldCoffeeId: oldCoffeeId,
      oldDoseG: oldDoseG,
      newCoffeeId: newCoffeeId,
      newDoseG: newDoseG,
    );
    final depleted = <Coffee>[];
    for (final ch in changes) {
      await _pb.collection('coffees').update(ch.coffeeId, body: {
        'remaining_g': ch.remainingG,
        'status': ch.status.api,
      });
      if (ch.depleted) depleted.add(coffees[ch.coffeeId]!);
    }
    if (changes.isNotEmpty) requestReload('coffees');
    return depleted;
  }

  /// Letzte Brühung einer Sorte (für „Letzte Parameter übernehmen“).
  Brew? lastBrewFor(String coffeeId) =>
      (_ref.read(brewsProvider).value ?? const <Brew>[]).firstWhereOrNull((b) => b.coffeeId == coffeeId);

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

  /// Übernimmt einen Einkaufslisten-Eintrag als neuen Bestand (Vorrat).
  /// Stammdaten werden von der verknüpften Sorte kopiert, falls vorhanden.
  Future<Coffee> shoppingItemToStock(ShoppingItem i, {double? priceEur, DateTime? roastDate}) async {
    final source = i.coffeeId == null ? null : _ref.read(coffeeMapProvider)[i.coffeeId];
    final now = DateTime.now();
    final c = (source ?? Coffee(name: i.coffeeName, roasterName: i.roasterName)).copyWith(
      bagSizeG: i.targetSizeG,
      remainingG: i.targetSizeG,
      status: CoffeeStatus.stock,
      purchaseDate: () => now,
      roastDate: () => roastDate,
      priceEur: () => priceEur ?? source?.priceEur,
      isFavorite: source?.isFavorite ?? false,
    );
    final created = await saveCoffee(Coffee.fromJson({...c.toJson(), 'id': ''}));
    await deleteShoppingItem(i);
    return created;
  }
}
