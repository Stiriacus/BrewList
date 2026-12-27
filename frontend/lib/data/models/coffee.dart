import 'enums.dart';
import 'json_utils.dart';

class Coffee {
  const Coffee({
    this.id = '',
    this.collectionId = '',
    required this.name,
    this.roasterName = '',
    this.roasterId,
    this.originCountry = '',
    this.originRegion = '',
    this.altitude = '',
    this.process,
    this.roastLevel,
    this.tastingNotes = const [],
    this.purchaseDate,
    this.roastDate,
    this.bagSizeG = 250,
    this.remainingG = 250,
    this.priceEur,
    this.status = CoffeeStatus.active,
    this.isFavorite = false,
    this.image = '',
    this.externalSourceId,
    this.created,
  });

  final String id;
  final String collectionId;
  final String name;
  final String roasterName;
  final String? roasterId;
  final String originCountry;
  final String originRegion;
  final String altitude;
  final Process? process;
  final RoastLevel? roastLevel;
  final List<String> tastingNotes;
  final DateTime? purchaseDate;
  final DateTime? roastDate;
  final double bagSizeG;
  final double remainingG;
  final double? priceEur;
  final CoffeeStatus status;
  final bool isFavorite;
  final String image;
  final String? externalSourceId;
  final DateTime? created;

  /// Füllstand 0..1.
  double get fillLevel => bagSizeG <= 0 ? 0 : (remainingG / bagSizeG).clamp(0.0, 1.0);

  double? get pricePerGram =>
      (priceEur == null || bagSizeG <= 0) ? null : priceEur! / bagSizeG;

  String get originLabel =>
      [originCountry, originRegion].where((e) => e.isNotEmpty).join(' · ');

  factory Coffee.fromJson(Map<String, dynamic> j) => Coffee(
        id: asString(j['id']),
        collectionId: asString(j['collectionId']),
        name: asString(j['name']),
        roasterName: asString(j['roaster_name']),
        roasterId: asNullableString(j['roaster_id']),
        originCountry: asString(j['origin_country']),
        originRegion: asString(j['origin_region']),
        altitude: asString(j['altitude']),
        process: Process.fromApi(asNullableString(j['process'])),
        roastLevel: RoastLevel.fromApi(asNullableString(j['roast_level'])),
        tastingNotes: asStringList(j['tasting_notes']),
        purchaseDate: asDate(j['purchase_date']),
        roastDate: asDate(j['roast_date']),
        bagSizeG: asDouble(j['bag_size_g']) ?? 0,
        remainingG: asDouble(j['remaining_g']) ?? 0,
        // PocketBase speichert leere Zahlenfelder als 0 → 0 € gilt als „kein Preis“.
        priceEur: (asDouble(j['price_eur']) ?? 0) > 0 ? asDouble(j['price_eur']) : null,
        status: CoffeeStatus.fromApi(asNullableString(j['status'])),
        isFavorite: asBool(j['is_favorite']),
        image: asString(j['image']),
        externalSourceId: asNullableString(j['external_source_id']),
        created: asDate(j['created']),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'roaster_name': roasterName,
        'roaster_id': roasterId ?? '',
        'origin_country': originCountry,
        'origin_region': originRegion,
        'altitude': altitude,
        'process': process?.api ?? '',
        'roast_level': roastLevel?.api ?? '',
        'tasting_notes': tastingNotes,
        'purchase_date': dateToApi(purchaseDate) ?? '',
        'roast_date': dateToApi(roastDate) ?? '',
        'bag_size_g': bagSizeG,
        'remaining_g': remainingG,
        'price_eur': priceEur,
        'status': status.api,
        'is_favorite': isFavorite,
        'external_source_id': externalSourceId ?? '',
      };

  Coffee copyWith({
    String? name,
    String? roasterName,
    String? Function()? roasterId,
    String? originCountry,
    String? originRegion,
    String? altitude,
    Process? Function()? process,
    RoastLevel? Function()? roastLevel,
    List<String>? tastingNotes,
    DateTime? Function()? purchaseDate,
    DateTime? Function()? roastDate,
    double? bagSizeG,
    double? remainingG,
    double? Function()? priceEur,
    CoffeeStatus? status,
    bool? isFavorite,
    String? externalSourceId,
  }) =>
      Coffee(
        id: id,
        collectionId: collectionId,
        name: name ?? this.name,
        roasterName: roasterName ?? this.roasterName,
        roasterId: roasterId != null ? roasterId() : this.roasterId,
        originCountry: originCountry ?? this.originCountry,
        originRegion: originRegion ?? this.originRegion,
        altitude: altitude ?? this.altitude,
        process: process != null ? process() : this.process,
        roastLevel: roastLevel != null ? roastLevel() : this.roastLevel,
        tastingNotes: tastingNotes ?? this.tastingNotes,
        purchaseDate: purchaseDate != null ? purchaseDate() : this.purchaseDate,
        roastDate: roastDate != null ? roastDate() : this.roastDate,
        bagSizeG: bagSizeG ?? this.bagSizeG,
        remainingG: remainingG ?? this.remainingG,
        priceEur: priceEur != null ? priceEur() : this.priceEur,
        status: status ?? this.status,
        isFavorite: isFavorite ?? this.isFavorite,
        image: image,
        externalSourceId: externalSourceId ?? this.externalSourceId,
        created: created,
      );
}
