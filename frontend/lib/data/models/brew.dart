import '../../core/brew_math.dart';
import 'enums.dart';
import 'json_utils.dart';

class Brew {
  const Brew({
    this.id = '',
    required this.coffeeId,
    this.bagId,
    this.recipeId,
    required this.brewedAt,
    this.method = BrewMethod.v60,
    this.doseG = 0,
    this.waterG = 0,
    this.waterTempC,
    this.grinder = '',
    this.grindSetting = '',
    this.brewTimeSec,
    this.rating = 0,
    this.acidity = 0,
    this.sweetness = 0,
    this.body = 0,
    this.bitterness = 0,
    this.aroma = 0,
    this.notes = '',
    this.stockDeductedG,
    this.equipmentIds = const [],
    this.tdsPct,
    this.beverageG,
    this.waterRecipe = '',
    this.waterHardnessDh,
    this.pressureBar,
    this.preinfusionSec,
  });

  final String id;
  final String coffeeId;

  /// Verwendete Packung; leer lassen, dann wählt der Server die nächste.
  final String? bagId;
  final String? recipeId;
  final DateTime brewedAt;
  final BrewMethod method;
  final double doseG;
  final double waterG;
  final double? waterTempC;
  final String grinder;
  final String grindSetting;
  final int? brewTimeSec;
  final double rating;
  final int acidity;
  final int sweetness;
  final int body;
  final int bitterness;
  final int aroma;
  final String notes;

  /// Menge, die diese Brühung tatsächlich vom Bestand abgezogen hat (≤ Dosis).
  /// Wird vom Server verwaltet und nie gesendet.
  final double? stockDeductedG;

  /// Verwendete Geräte.
  final List<String> equipmentIds;

  /// Gemessene Stärke in Prozent (Refraktometer).
  final double? tdsPct;

  /// Gewogene Getränkemenge; ohne Angabe wird sie geschätzt.
  final double? beverageG;

  /// Wasser oder Wasserrezept, z. B. „Third Wave Water“.
  final String waterRecipe;
  final double? waterHardnessDh;

  /// Nur Espresso.
  final double? pressureBar;
  final int? preinfusionSec;

  /// Extraktion in Prozent, `null` ohne TDS-Messung.
  double? get extractionPct =>
      BrewMath.extraction(tdsPct: tdsPct, doseG: doseG, waterG: waterG, beverageG: beverageG, espresso: method.isEspresso);

  /// Wird nie gespeichert vertraut, sondern immer aus Wasser/Dosis berechnet.
  double get ratio => doseG <= 0 ? 0 : waterG / doseG;

  bool get hasSensory =>
      acidity + sweetness + body + bitterness + aroma > 0;

  String get grindLabel =>
      [grinder, grindSetting].where((e) => e.isNotEmpty).join(': ');

  /// PocketBase speichert leere Zahlenfelder als 0.
  static double? _positive(Object? v) => (asDouble(v) ?? 0) > 0 ? asDouble(v) : null;

  factory Brew.fromJson(Map<String, dynamic> j) => Brew(
        id: asString(j['id']),
        coffeeId: asString(j['coffee_id']),
        bagId: asNullableString(j['bag_id']),
        recipeId: asNullableString(j['recipe_id']),
        brewedAt: asDate(j['brewed_at']) ?? asDate(j['created']) ?? DateTime.now(),
        method: BrewMethod.fromApi(asNullableString(j['method'])),
        doseG: asDouble(j['dose_g']) ?? 0,
        waterG: asDouble(j['water_g']) ?? 0,
        waterTempC: (asDouble(j['water_temp_c']) ?? 0) > 0 ? asDouble(j['water_temp_c']) : null,
        grinder: asString(j['grinder']),
        grindSetting: asString(j['grind_setting']),
        brewTimeSec: (asInt(j['brew_time_sec']) ?? 0) > 0 ? asInt(j['brew_time_sec']) : null,
        rating: asDouble(j['rating']) ?? 0,
        acidity: asInt(j['acidity']) ?? 0,
        sweetness: asInt(j['sweetness']) ?? 0,
        body: asInt(j['body']) ?? 0,
        bitterness: asInt(j['bitterness']) ?? 0,
        aroma: asInt(j['aroma']) ?? 0,
        notes: asString(j['notes']),
        stockDeductedG: asDouble(j['stock_deducted_g']),
        equipmentIds: asStringList(j['equipment_ids']),
        tdsPct: _positive(j['tds_pct']),
        beverageG: _positive(j['beverage_g']),
        waterHardnessDh: _positive(j['water_hardness_dh']),
        pressureBar: _positive(j['pressure_bar']),
        waterRecipe: asString(j['water_recipe']),
        preinfusionSec: _positive(j['preinfusion_sec'])?.round(),
      );

  Map<String, dynamic> toJson() => {
        'coffee_id': coffeeId,
        'bag_id': bagId ?? '',
        'recipe_id': recipeId ?? '',
        'brewed_at': dateToApi(brewedAt),
        'method': method.api,
        'dose_g': doseG,
        'water_g': waterG,
        'ratio': double.parse(ratio.toStringAsFixed(2)),
        'water_temp_c': waterTempC,
        'grinder': grinder,
        'grind_setting': grindSetting,
        'brew_time_sec': brewTimeSec,
        'rating': rating,
        'acidity': acidity,
        'sweetness': sweetness,
        'body': body,
        'bitterness': bitterness,
        'aroma': aroma,
        'notes': notes,
        'equipment_ids': equipmentIds,
        'tds_pct': tdsPct,
        'beverage_g': beverageG,
        'water_hardness_dh': waterHardnessDh,
        'pressure_bar': pressureBar,
        'water_recipe': waterRecipe,
        'preinfusion_sec': preinfusionSec,
      };
}

/// Vorbelegung für das Log-Formular (aus Timer, „Wiederholen“ oder Rechner).
class BrewDraft {
  const BrewDraft({
    this.coffeeId,
    this.recipeId,
    this.method,
    this.doseG,
    this.waterG,
    this.waterTempC,
    this.grinder,
    this.grindSetting,
    this.brewTimeSec,
    this.equipmentIds,
    this.waterRecipe,
    this.waterHardnessDh,
    this.pressureBar,
    this.preinfusionSec,
  });

  final String? coffeeId;
  final String? recipeId;
  final BrewMethod? method;
  final double? doseG;
  final double? waterG;
  final double? waterTempC;
  final String? grinder;
  final String? grindSetting;
  final int? brewTimeSec;
  final List<String>? equipmentIds;
  final String? waterRecipe;
  final double? waterHardnessDh;
  final double? pressureBar;
  final int? preinfusionSec;

  factory BrewDraft.fromBrew(Brew b) => BrewDraft(
        coffeeId: b.coffeeId,
        recipeId: b.recipeId,
        method: b.method,
        doseG: b.doseG,
        waterG: b.waterG,
        waterTempC: b.waterTempC,
        grinder: b.grinder,
        grindSetting: b.grindSetting,
        brewTimeSec: b.brewTimeSec,
        equipmentIds: b.equipmentIds,
        waterRecipe: b.waterRecipe,
        waterHardnessDh: b.waterHardnessDh,
        pressureBar: b.pressureBar,
        preinfusionSec: b.preinfusionSec,
      );
}
