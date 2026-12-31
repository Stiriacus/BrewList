import 'enums.dart';
import 'json_utils.dart';

/// Eine gekaufte Packung einer Sorte. Ein Nachkauf ist eine weitere Packung,
/// Bewertungen und Brühungen bleiben bei der Sorte zusammen.
class Bag {
  const Bag({
    this.id = '',
    this.coffeeId = '',
    this.purchaseDate,
    this.roastDate,
    this.sizeG = 250,
    this.remainingG = 250,
    this.priceEur,
    this.status = CoffeeStatus.active,
    this.notes = '',
    this.frozenAt,
    this.frozenDays = 0,
    this.created,
  });

  final String id;
  final String coffeeId;
  final DateTime? purchaseDate;
  final DateTime? roastDate;
  final double sizeG;
  final double remainingG;
  final double? priceEur;
  final CoffeeStatus status;
  final String notes;

  /// Seit wann eingefroren, `null` = nicht eingefroren.
  final DateTime? frozenAt;

  /// Frühere Gefrierzeiten in Tagen (zählt der Server beim Auftauen).
  final double frozenDays;
  final DateTime? created;

  /// Füllstand 0..1.
  double get fillLevel => sizeG <= 0 ? 0 : (remainingG / sizeG).clamp(0.0, 1.0);

  double? get pricePerGram => (priceEur == null || sizeG <= 0) ? null : priceEur! / sizeG;

  factory Bag.fromJson(Map<String, dynamic> j) => Bag(
        id: asString(j['id']),
        coffeeId: asString(j['coffee_id']),
        purchaseDate: asDate(j['purchase_date']),
        roastDate: asDate(j['roast_date']),
        sizeG: asDouble(j['size_g']) ?? 0,
        remainingG: asDouble(j['remaining_g']) ?? 0,
        // PocketBase speichert leere Zahlenfelder als 0 → 0 € gilt als „kein Preis“.
        priceEur: (asDouble(j['price_eur']) ?? 0) > 0 ? asDouble(j['price_eur']) : null,
        status: CoffeeStatus.fromApi(asNullableString(j['status'])),
        notes: asString(j['notes']),
        frozenAt: asDate(j['frozen_at']),
        frozenDays: asDouble(j['frozen_days']) ?? 0,
        created: asDate(j['created']),
      );

  bool get isFrozen => frozenAt != null;

  /// Ohne die Gefrierfelder: Die ändert nur `setBagFrozen` bzw. der Server.
  Map<String, dynamic> toJson() => {
        'coffee_id': coffeeId,
        'purchase_date': dateToApi(purchaseDate) ?? '',
        'roast_date': dateToApi(roastDate) ?? '',
        'size_g': sizeG,
        'remaining_g': remainingG,
        'price_eur': priceEur,
        'status': status.api,
        'notes': notes,
      };

  Bag copyWith({
    String? coffeeId,
    DateTime? Function()? purchaseDate,
    DateTime? Function()? roastDate,
    double? sizeG,
    double? remainingG,
    double? Function()? priceEur,
    CoffeeStatus? status,
    String? notes,
  }) =>
      Bag(
        id: id,
        coffeeId: coffeeId ?? this.coffeeId,
        purchaseDate: purchaseDate != null ? purchaseDate() : this.purchaseDate,
        roastDate: roastDate != null ? roastDate() : this.roastDate,
        sizeG: sizeG ?? this.sizeG,
        remainingG: remainingG ?? this.remainingG,
        priceEur: priceEur != null ? priceEur() : this.priceEur,
        status: status ?? this.status,
        notes: notes ?? this.notes,
        frozenAt: frozenAt,
        frozenDays: frozenDays,
        created: created,
      );

  /// Reihenfolge, in der Packungen verbraucht werden (wie auf dem Server in
  /// `pb_hooks/lib/stock.js`): offene vor verschlossenen, älteste Röstung zuerst,
  /// eingefrorene zuletzt.
  static Bag? pick(Iterable<Bag> bags) {
    final sorted = bags.toList()
      ..sort((a, b) {
        for (final f in <DateTime? Function(Bag)>[(b) => b.roastDate, (b) => b.purchaseDate, (b) => b.created]) {
          final c = (f(a) ?? DateTime(0)).compareTo(f(b) ?? DateTime(0));
          if (c != 0) return c;
        }
        return 0;
      });
    Bag? first(bool Function(Bag) test) => sorted.where(test).firstOrNull;
    bool full(Bag b) => b.status != CoffeeStatus.empty && b.remainingG > 0;
    final onlyFrozen = !sorted.any((b) => full(b) && !b.isFrozen);
    bool ready(Bag b) => full(b) && (onlyFrozen || !b.isFrozen);
    return first((b) => b.status == CoffeeStatus.active && ready(b)) ??
        first((b) => b.status == CoffeeStatus.stock && ready(b)) ??
        first((b) => b.status == CoffeeStatus.active) ??
        sorted.lastOrNull;
  }
}
