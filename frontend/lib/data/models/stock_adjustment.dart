import '../../l10n/l10n.dart';
import 'json_utils.dart';

enum AdjustmentReason {
  dialIn('dial_in'),
  spilled('spilled'),
  gifted('gifted'),
  correction('correction'),
  other('other');

  const AdjustmentReason(this.api);
  final String api;

  static AdjustmentReason fromApi(String? v) => values.firstWhere((r) => r.api == v, orElse: () => other);

  String get label => switch (this) {
        dialIn => l10n.coffeesReasonDialIn,
        spilled => l10n.coffeesReasonSpilled,
        gifted => l10n.coffeesReasonGifted,
        correction => l10n.coffeesReasonCorrection,
        other => l10n.coffeesReasonOther,
      };
}

/// Bestandsänderung ohne Brühung. Positive Mengen sind entnommen.
class StockAdjustment {
  const StockAdjustment({
    this.id = '',
    required this.bagId,
    required this.amountG,
    required this.reason,
    this.note = '',
    this.adjustedAt,
  });

  final String id;
  final String bagId;
  final double amountG;
  final AdjustmentReason reason;
  final String note;
  final DateTime? adjustedAt;

  factory StockAdjustment.fromJson(Map<String, dynamic> j) => StockAdjustment(
        id: asString(j['id']),
        bagId: asString(j['bag_id']),
        amountG: asDouble(j['amount_g']) ?? 0,
        reason: AdjustmentReason.fromApi(asNullableString(j['reason'])),
        note: asString(j['note']),
        adjustedAt: asDate(j['adjusted_at']),
      );

  Map<String, dynamic> toJson() => {
        'bag_id': bagId,
        'amount_g': amountG,
        'reason': reason.api,
        'note': note,
        'adjusted_at': dateToApi(adjustedAt) ?? '',
      };
}
