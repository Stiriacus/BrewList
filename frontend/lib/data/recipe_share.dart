import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/recipe.dart';
import 'pb_client.dart';

/// Ein gelesenes Rezept samt Hinweisen, was beim Umwandeln geraten wurde.
class ImportedRecipe {
  const ImportedRecipe(this.recipe, this.warnings);
  final Recipe recipe;
  final List<String> warnings;

  factory ImportedRecipe.fromJson(Map<String, dynamic> j) => ImportedRecipe(
        Recipe.fromJson((j['recipe'] as Map).cast<String, dynamic>()),
        [for (final w in j['warnings'] as List? ?? const []) '$w'],
      );
}

/// Teilen-Link: Das ganze Rezept steckt komprimiert im Link. Er funktioniert
/// deshalb auch in einer fremden BrewList, die diesen Server nicht erreicht.
abstract final class RecipeLink {
  static const param = 'import';

  static String encode(Recipe r) {
    final json = r.toJson()..remove('is_preset');
    return base64Url.encode(const ZLibEncoder().encodeBytes(utf8.encode(jsonEncode(json)))).replaceAll('=', '');
  }

  static String url(String base, Recipe r) => '$base/recipes?$param=${encode(r)}';

  /// Rezept-JSON aus dem Link-Parameter; wirft [FormatException].
  static String decode(String payload) {
    try {
      final bytes = const ZLibDecoder().decodeBytes(base64Url.decode(base64Url.normalize(payload)));
      final text = utf8.decode(bytes);
      jsonDecode(text);
      return text;
    } catch (_) {
      throw const FormatException('broken recipe link');
    }
  }

  /// Eingefügter Text: aus einem Teilen-Link das Rezept, sonst unverändert.
  static String unwrap(String text) {
    final m = RegExp('^\\S+[?&]$param=([A-Za-z0-9_=-]+)\\S*\$').firstMatch(text.trim());
    return m == null ? text : decode(m[1]!);
  }
}

/// Rezepttext aus einer Datei: JSON, HTML oder ZIP mit JSON-Dateien. Ein
/// Tandoor-Export ist ein ZIP, das je Rezept ein weiteres ZIP enthält.
String recipeTextFromFile(Uint8List bytes) {
  if (!_isZip(bytes)) return utf8.decode(bytes, allowMalformed: true);
  final found = <Object?>[];
  void read(Uint8List zip, int depth) {
    for (final f in ZipDecoder().decodeBytes(zip).files.where((f) => f.isFile)) {
      final name = f.name.toLowerCase();
      if (!name.endsWith('.json') && !name.endsWith('.zip')) continue;
      final content = f.readBytes() ?? Uint8List(0);
      if (_isZip(content)) {
        if (depth < 2) read(content, depth + 1);
      } else {
        try {
          found.add(jsonDecode(utf8.decode(content)));
        } on FormatException {
          // Keine Rezeptdatei.
        }
      }
    }
  }

  read(bytes, 0);
  return jsonEncode({'recipes': found});
}

bool _isZip(List<int> b) => b.length > 4 && b[0] == 0x50 && b[1] == 0x4B;

/// ZIP wie von Tandoor selbst exportiert (Import dort: „Tandoor“).
Uint8List tandoorZip(Map<String, dynamic> recipeJson) {
  final inner = ZipEncoder().encodeBytes(Archive()..add(ArchiveFile.string('recipe.json', jsonEncode(recipeJson))));
  return ZipEncoder().encodeBytes(Archive()..add(ArchiveFile.noCompress('1.zip', inner.length, inner)));
}

final recipeShareProvider = Provider<RecipeShareService>((ref) => RecipeShareService(ref));

/// Umwandlung in andere Formate macht der Server, damit App und API gleich arbeiten.
class RecipeShareService {
  RecipeShareService(this._ref);
  final Ref _ref;

  Future<Map<String, dynamic>> export(Recipe r, String format, String lang) =>
      _ref.read(pbProvider).send<Map<String, dynamic>>(
        '/api/brewlist/recipes/${r.id}/export',
        query: {'format': format, 'lang': lang},
      );

  Future<List<ImportedRecipe>> import(String text, {required bool preview}) async {
    final res = await _ref.read(pbProvider).send<Map<String, dynamic>>(
      '/api/brewlist/recipes/import',
      method: 'POST',
      query: {if (preview) 'dry_run': '1'},
      body: {'text': text},
    );
    if (!preview) requestReload('recipes');
    return [for (final r in res['results'] as List) ImportedRecipe.fromJson((r as Map).cast<String, dynamic>())];
  }
}
