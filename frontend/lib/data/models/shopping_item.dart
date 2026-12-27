import 'json_utils.dart';

class ShoppingItem {
  const ShoppingItem({
    this.id = '',
    required this.coffeeName,
    this.roasterName = '',
    this.coffeeId,
    this.targetSizeG = 250,
    this.notes = '',
    this.isChecked = false,
    this.created,
  });

  final String id;
  final String coffeeName;
  final String roasterName;
  final String? coffeeId;
  final double targetSizeG;
  final String notes;
  final bool isChecked;
  final DateTime? created;

  factory ShoppingItem.fromJson(Map<String, dynamic> j) => ShoppingItem(
        id: asString(j['id']),
        coffeeName: asString(j['coffee_name']),
        roasterName: asString(j['roaster_name']),
        coffeeId: asNullableString(j['coffee_id']),
        targetSizeG: asDouble(j['target_size_g']) ?? 250,
        notes: asString(j['notes']),
        isChecked: asBool(j['is_checked']),
        created: asDate(j['created']),
      );

  Map<String, dynamic> toJson() => {
        'coffee_name': coffeeName,
        'roaster_name': roasterName,
        'coffee_id': coffeeId ?? '',
        'target_size_g': targetSizeG,
        'notes': notes,
        'is_checked': isChecked,
      };
}
