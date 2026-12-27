import 'enums.dart';
import 'json_utils.dart';

class RecipePhase {
  const RecipePhase({
    required this.step,
    required this.title,
    this.waterAddG = 0,
    this.durationSec = 30,
    this.instruction = '',
  });

  final int step;
  final String title;
  final double waterAddG;
  final int durationSec;
  final String instruction;

  factory RecipePhase.fromJson(Map<String, dynamic> j) => RecipePhase(
        step: asInt(j['step']) ?? 0,
        title: asString(j['title']),
        waterAddG: asDouble(j['water_add_g']) ?? 0,
        durationSec: asInt(j['duration_sec']) ?? 0,
        instruction: asString(j['instruction']),
      );

  Map<String, dynamic> toJson() => {
        'step': step,
        'title': title,
        'water_add_g': waterAddG,
        'duration_sec': durationSec,
        'instruction': instruction,
      };

  RecipePhase copyWith({int? step, String? title, double? waterAddG, int? durationSec, String? instruction}) =>
      RecipePhase(
        step: step ?? this.step,
        title: title ?? this.title,
        waterAddG: waterAddG ?? this.waterAddG,
        durationSec: durationSec ?? this.durationSec,
        instruction: instruction ?? this.instruction,
      );
}

class Recipe {
  const Recipe({
    this.id = '',
    required this.name,
    this.author = 'Eigene',
    this.method = BrewMethod.v60,
    this.defaultDoseG = 15,
    this.defaultRatio = 16,
    this.waterTempC = 93,
    this.isPreset = false,
    this.description = '',
    this.phases = const [],
  });

  final String id;
  final String name;
  final String author;
  final BrewMethod method;
  final double defaultDoseG;
  final double defaultRatio;
  final double waterTempC;
  final bool isPreset;
  final String description;
  final List<RecipePhase> phases;

  double get totalWaterG => phases.fold(0, (s, p) => s + p.waterAddG);
  int get totalDurationSec => phases.fold(0, (s, p) => s + p.durationSec);
  double get defaultWaterG => defaultDoseG * defaultRatio;

  factory Recipe.fromJson(Map<String, dynamic> j) {
    final raw = j['phases'];
    final phases = raw is List
        ? raw.whereType<Map>().map((e) => RecipePhase.fromJson(Map<String, dynamic>.from(e))).toList()
        : <RecipePhase>[];
    phases.sort((a, b) => a.step.compareTo(b.step));
    return Recipe(
      id: asString(j['id']),
      name: asString(j['name']),
      author: asString(j['author']),
      method: BrewMethod.fromApi(asNullableString(j['method'])),
      defaultDoseG: asDouble(j['default_dose_g']) ?? 15,
      defaultRatio: asDouble(j['default_ratio']) ?? 16,
      waterTempC: asDouble(j['water_temp_c']) ?? 93,
      isPreset: asBool(j['is_preset']),
      description: asString(j['description']),
      phases: phases,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'author': author,
        'method': method.api,
        'default_dose_g': defaultDoseG,
        'default_ratio': defaultRatio,
        'water_temp_c': waterTempC,
        'is_preset': isPreset,
        'description': description,
        'phases': [for (var i = 0; i < phases.length; i++) phases[i].copyWith(step: i + 1).toJson()],
      };

  Recipe copyWith({
    String? name,
    String? author,
    BrewMethod? method,
    double? defaultDoseG,
    double? defaultRatio,
    double? waterTempC,
    String? description,
    List<RecipePhase>? phases,
  }) =>
      Recipe(
        id: id,
        name: name ?? this.name,
        author: author ?? this.author,
        method: method ?? this.method,
        defaultDoseG: defaultDoseG ?? this.defaultDoseG,
        defaultRatio: defaultRatio ?? this.defaultRatio,
        waterTempC: waterTempC ?? this.waterTempC,
        isPreset: isPreset,
        description: description ?? this.description,
        phases: phases ?? this.phases,
      );
}
