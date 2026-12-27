import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'models/coffee.dart';
import 'models/enums.dart';
import 'models/json_utils.dart';
import 'settings_store.dart';

/// Ein Treffer der Stammdaten-Suche.
class CoffeeTemplate {
  const CoffeeTemplate({
    required this.sourceId,
    required this.name,
    this.roasterName = '',
    this.originCountry = '',
    this.originRegion = '',
    this.altitude = '',
    this.process,
    this.roastLevel,
    this.tastingNotes = const [],
    this.source = 'Lokal',
  });

  final String sourceId;
  final String name;
  final String roasterName;
  final String originCountry;
  final String originRegion;
  final String altitude;
  final Process? process;
  final RoastLevel? roastLevel;
  final List<String> tastingNotes;
  final String source;

  /// Akzeptiert verschiedene Feldnamen gängiger Kaffee-APIs.
  factory CoffeeTemplate.fromJson(Map<String, dynamic> j, {String source = 'Lokal'}) {
    String pick(List<String> keys) {
      for (final k in keys) {
        final v = j[k];
        if (v is Map && v['name'] != null) return v['name'].toString();
        if (v != null && v.toString().trim().isNotEmpty) return v.toString().trim();
      }
      return '';
    }

    var altitude = pick(['altitude', 'elevation', 'altitude_m', 'masl']);
    if (altitude.isNotEmpty && RegExp(r'^\d+$').hasMatch(altitude)) altitude = '${altitude}m';

    return CoffeeTemplate(
      sourceId: pick(['id', '_id', 'uuid', 'slug']),
      name: pick(['name', 'title', 'coffee_name', 'product_name']),
      roasterName: pick(['roaster_name', 'roaster', 'brand', 'company']),
      originCountry: pick(['origin_country', 'country', 'origin']),
      originRegion: pick(['origin_region', 'region', 'farm', 'producer']),
      altitude: altitude,
      process: Process.fromApi(pick(['process', 'processing', 'processing_method'])),
      roastLevel: RoastLevel.fromApi(pick(['roast_level', 'roast', 'roast_profile'])),
      tastingNotes: asStringList(j['tasting_notes'] ?? j['notes'] ?? j['flavors'] ?? j['flavor_notes']),
      source: source,
    );
  }

  Coffee toCoffee() => Coffee(
        name: name,
        roasterName: roasterName,
        originCountry: originCountry,
        originRegion: originRegion,
        altitude: altitude,
        process: process,
        roastLevel: roastLevel,
        tastingNotes: tastingNotes,
        externalSourceId: sourceId.isEmpty ? null : sourceId,
      );

  bool matches(String q) {
    final hay = '$name $roasterName $originCountry $originRegion ${tastingNotes.join(' ')}'.toLowerCase();
    return q.toLowerCase().split(RegExp(r'\s+')).where((t) => t.isNotEmpty).every(hay.contains);
  }
}

/// Stammdaten-Import: konfigurierbare externe REST-API mit lokalem JSON-Fallback.
///
/// Die externe URL wird in den Einstellungen gepflegt, `{q}` ist der Platzhalter
/// für den Suchbegriff (z. B. `https://example.org/api/coffees?search={q}`).
/// Erwartet wird ein JSON-Array oder ein Objekt mit `items`/`results`/`data`.
class ExternalCoffeeApiService {
  ExternalCoffeeApiService(this.apiUrl, {http.Client? client}) : _client = client ?? http.Client();

  final String apiUrl;
  final http.Client _client;
  List<CoffeeTemplate>? _local;

  Future<List<CoffeeTemplate>> localCatalog() async {
    if (_local != null) return _local!;
    final raw = await rootBundle.loadString('assets/data/coffees.json');
    final list = jsonDecode(raw) as List;
    return _local = [
      for (final e in list) CoffeeTemplate.fromJson(Map<String, dynamic>.from(e as Map)),
    ];
  }

  /// Liefert Treffer und die Info, ob die externe Quelle erreichbar war.
  Future<({List<CoffeeTemplate> items, bool usedFallback})> search(String query) async {
    final q = query.trim();
    if (apiUrl.isNotEmpty && q.length >= 2) {
      try {
        final uri = Uri.parse(apiUrl.replaceAll('{q}', Uri.encodeQueryComponent(q)));
        final res = await _client.get(uri, headers: {'Accept': 'application/json'}).timeout(const Duration(seconds: 6));
        if (res.statusCode == 200) {
          final items = parseResponse(jsonDecode(utf8.decode(res.bodyBytes)), source: uri.host);
          if (items.isNotEmpty) return (items: items.take(50).toList(), usedFallback: false);
        }
      } catch (_) {
        // → lokaler Fallback
      }
    }
    final local = await localCatalog();
    final hits = q.isEmpty ? local : local.where((c) => c.matches(q)).toList();
    return (items: hits, usedFallback: apiUrl.isNotEmpty);
  }

  static List<CoffeeTemplate> parseResponse(Object? body, {String source = 'API'}) {
    Object? list = body;
    if (body is Map) {
      list = body['items'] ?? body['results'] ?? body['data'] ?? body['coffees'];
    }
    if (list is! List) return const [];
    return [
      for (final e in list)
        if (e is Map) CoffeeTemplate.fromJson(Map<String, dynamic>.from(e), source: source),
    ].where((t) => t.name.isNotEmpty).toList();
  }
}

final externalCoffeeApiProvider = Provider<ExternalCoffeeApiService>(
  (ref) => ExternalCoffeeApiService(ref.watch(settingsProvider.select((s) => s.externalApiUrl))),
);
