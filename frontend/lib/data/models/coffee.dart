import 'bag.dart';
import 'enums.dart';
import 'json_utils.dart';

/// Eine Sorte (Stammdaten) mit ihren Packungen. Bestand, Preis und Datumswerte
/// kommen aus der gerade betrachteten Packung [bag].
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
    this.isFavorite = false,
    this.image = '',
    this.externalSourceId,
    this.peakFromDays,
    this.peakToDays,
    this.created,
    this.bags = const [],
    this.focusBagId,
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
  final bool isFavorite;
  final String image;
  final String? externalSourceId;

  /// Eigenes Trinkfenster in Tagen nach der Röstung, `null` = nach Röstgrad.
  final int? peakFromDays;
  final int? peakToDays;
  final DateTime? created;

  final List<Bag> bags;

  /// Ausdrücklich gewählte Packung (z. B. eine Karte im Regal).
  final String? focusBagId;

  /// Betrachtete Packung: die gewählte, sonst die als Nächstes verwendete.
  Bag? get bag => bagById(focusBagId) ?? Bag.pick(bags);

  Bag? bagById(String? id) => id == null ? null : bags.where((b) => b.id == id).firstOrNull;

  DateTime? get purchaseDate => bag?.purchaseDate;
  DateTime? get roastDate => bag?.roastDate;
  double get bagSizeG => bag?.sizeG ?? 0;
  double get remainingG => bag?.remainingG ?? 0;
  double? get priceEur => bag?.priceEur;
  CoffeeStatus get status => bag?.status ?? CoffeeStatus.empty;
  double get fillLevel => bag?.fillLevel ?? 0;
  double? get pricePerGram => bag?.pricePerGram;

  /// Rest über alle nicht leeren Packungen.
  double get totalRemainingG =>
      bags.where((b) => b.status != CoffeeStatus.empty).fold(0, (s, b) => s + b.remainingG);

  Coffee withBags(List<Bag> bags) => _with(bags, focusBagId);

  /// Dieselbe Sorte mit Blick auf eine bestimmte Packung.
  Coffee focus(Bag b) => _with(bags, b.id);

  String get originLabel =>
      [originCountry, originRegion].where((e) => e.isNotEmpty).join(' · ');

  static int? _days(Object? v) => (asDouble(v) ?? 0) > 0 ? asDouble(v)!.round() : null;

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
        isFavorite: asBool(j['is_favorite']),
        image: asString(j['image']),
        externalSourceId: asNullableString(j['external_source_id']),
        peakFromDays: _days(j['peak_from_days']),
        peakToDays: _days(j['peak_to_days']),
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
        'is_favorite': isFavorite,
        'external_source_id': externalSourceId ?? '',
        'peak_from_days': peakFromDays ?? 0,
        'peak_to_days': peakToDays ?? 0,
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
    bool? isFavorite,
    String? externalSourceId,
    int? Function()? peakFromDays,
    int? Function()? peakToDays,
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
        isFavorite: isFavorite ?? this.isFavorite,
        image: image,
        externalSourceId: externalSourceId ?? this.externalSourceId,
        peakFromDays: peakFromDays != null ? peakFromDays() : this.peakFromDays,
        peakToDays: peakToDays != null ? peakToDays() : this.peakToDays,
        created: created,
        bags: bags,
        focusBagId: focusBagId,
      );

  Coffee _with(List<Bag> bags, String? focusBagId) => Coffee(
        id: id,
        collectionId: collectionId,
        name: name,
        roasterName: roasterName,
        roasterId: roasterId,
        originCountry: originCountry,
        originRegion: originRegion,
        altitude: altitude,
        process: process,
        roastLevel: roastLevel,
        tastingNotes: tastingNotes,
        isFavorite: isFavorite,
        image: image,
        externalSourceId: externalSourceId,
        peakFromDays: peakFromDays,
        peakToDays: peakToDays,
        created: created,
        bags: bags,
        focusBagId: focusBagId,
      );
}
