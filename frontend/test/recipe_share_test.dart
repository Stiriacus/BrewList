import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:brewlist/data/models/enums.dart';
import 'package:brewlist/data/models/recipe.dart';
import 'package:brewlist/data/recipe_share.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final recipe = Recipe(name: 'Süßer „V60“ ☕', method: BrewMethod.aeropress, defaultDoseG: 17.5, phases: [
    for (var i = 1; i <= 8; i++) RecipePhase(step: i, title: '$i. Aufguss', waterAddG: 50, instruction: 'Kreisend gießen'),
  ]);

  test('Link trägt das ganze Rezept und bleibt kurz genug für QR-Codes', () {
    final link = RecipeLink.url('https://kaffee.example', recipe);
    final back = Recipe.fromJson(jsonDecode(RecipeLink.unwrap(' $link\n')) as Map<String, dynamic>);
    expect(back.toJson(), recipe.toJson());
    expect(link.length, lessThan(1500));
    expect(Uri.parse(link).queryParameters[RecipeLink.param], RecipeLink.encode(recipe));
  });

  test('kaputter Link wird erkannt, anderer Text bleibt unverändert', () {
    expect(() => RecipeLink.decode('abc'), throwsFormatException);
    expect(() => RecipeLink.unwrap('https://x.example/recipes?import=abc'), throwsFormatException);
    expect(RecipeLink.unwrap('{"name":"?import=x y"}'), '{"name":"?import=x y"}');
  });

  test('Tandoor-ZIP: je Rezept ein ZIP im ZIP, andere Dateien zählen nicht', () {
    final zip = tandoorZip({'name': 'A', 'steps': <Object>[]});
    expect(ZipDecoder().decodeBytes(zip).files.single.name, '1.zip');
    expect(jsonDecode(recipeTextFromFile(zip)), {
      'recipes': [
        {'name': 'A', 'steps': <Object>[]},
      ],
    });
    final other = ZipEncoder().encodeBytes(Archive()..add(ArchiveFile.string('a.txt', '{}'))..add(ArchiveFile.string('b.json', 'kaputt')));
    expect(recipeTextFromFile(other), '{"recipes":[]}');
    expect(recipeTextFromFile(Uint8List.fromList(utf8.encode('<html>ö'))), '<html>ö');
  });
}
