import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import 'brew.dart';
import 'json_utils.dart';

enum EquipmentType {
  grinder,
  brewer,
  machine,
  kettle,
  scale,
  filter,
  other;

  static EquipmentType fromApi(String? v) => values.asNameMap()[v] ?? other;

  String get label => switch (this) {
        grinder => l10n.equipmentTypeGrinder,
        brewer => l10n.equipmentTypeBrewer,
        machine => l10n.equipmentTypeMachine,
        kettle => l10n.equipmentTypeKettle,
        scale => l10n.equipmentTypeScale,
        filter => l10n.equipmentTypeFilter,
        other => l10n.equipmentTypeOther,
      };

  IconData get icon => switch (this) {
        grinder => Icons.settings_input_component_outlined,
        brewer => Icons.coffee_outlined,
        machine => Icons.coffee_maker_outlined,
        kettle => Icons.water_drop_outlined,
        scale => Icons.scale_outlined,
        filter => Icons.filter_alt_outlined,
        other => Icons.category_outlined,
      };

  /// Übliche Wartung als Vorschlag beim Anlegen: (Titel, alle … Tage).
  List<(String, int)> get suggestedTasks => switch (this) {
        grinder => [(l10n.equipmentTaskClean, 30)],
        machine => [(l10n.equipmentTaskBackflush, 14), (l10n.equipmentTaskDescale, 90)],
        kettle => [(l10n.equipmentTaskDescale, 60)],
        _ => const [],
      };
}

class Equipment {
  const Equipment({this.id = '', required this.name, this.type = EquipmentType.other, this.notes = ''});
  final String id;
  final String name;
  final EquipmentType type;
  final String notes;

  factory Equipment.fromJson(Map<String, dynamic> j) => Equipment(
        id: asString(j['id']),
        name: asString(j['name']),
        type: EquipmentType.fromApi(asNullableString(j['type'])),
        notes: asString(j['notes']),
      );

  Map<String, dynamic> toJson() => {'name': name, 'type': type.name, 'notes': notes};

  /// Mit dem Gerät gebrüht – auch ältere Brühungen, bei denen die Mühle nur
  /// als Text eingetragen ist.
  bool usedIn(Brew b) =>
      b.equipmentIds.contains(id) ||
      (type == EquipmentType.grinder && b.grinder.trim().toLowerCase() == name.trim().toLowerCase());
}

/// Wiederkehrende Aufgabe, z. B. „Entkalken alle 60 Tage“.
class MaintenanceTask {
  const MaintenanceTask({
    this.id = '',
    required this.equipmentId,
    required this.title,
    this.intervalDays = 0,
    this.intervalBrews = 0,
    this.lastDoneAt,
  });

  final String id;
  final String equipmentId;
  final String title;

  /// 0 = zählt nicht nach Tagen bzw. Brühungen.
  final int intervalDays;
  final int intervalBrews;
  final DateTime? lastDoneAt;

  factory MaintenanceTask.fromJson(Map<String, dynamic> j) => MaintenanceTask(
        id: asString(j['id']),
        equipmentId: asString(j['equipment_id']),
        title: asString(j['title']),
        intervalDays: asInt(j['interval_days']) ?? 0,
        intervalBrews: asInt(j['interval_brews']) ?? 0,
        lastDoneAt: asDate(j['last_done_at']),
      );

  Map<String, dynamic> toJson() => {
        'equipment_id': equipmentId,
        'title': title,
        'interval_days': intervalDays,
        'interval_brews': intervalBrews,
      };
}

/// Stand einer Aufgabe: Was zuerst erreicht ist (Tage oder Brühungen), zählt.
class MaintenanceState {
  const MaintenanceState({required this.task, required this.equipment, this.daysLeft, this.brewsLeft});
  final MaintenanceTask task;
  final Equipment equipment;
  final int? daysLeft;
  final int? brewsLeft;

  bool get isDue => (daysLeft ?? 1) <= 0 || (brewsLeft ?? 1) <= 0;

  factory MaintenanceState.of(MaintenanceTask t, Equipment e, List<Brew> brews, {DateTime? now}) {
    final last = t.lastDoneAt;
    final n = now ?? DateTime.now();
    return MaintenanceState(
      task: t,
      equipment: e,
      daysLeft: t.intervalDays <= 0
          ? null
          : last == null
              ? 0
              : t.intervalDays - DateTime.utc(n.year, n.month, n.day).difference(DateTime.utc(last.year, last.month, last.day)).inDays,
      brewsLeft: t.intervalBrews <= 0
          ? null
          : t.intervalBrews - brews.where((b) => (last == null || b.brewedAt.isAfter(last)) && e.usedIn(b)).length,
    );
  }

  String get label {
    if (isDue) return l10n.equipmentDue;
    return [
      if (daysLeft != null) l10n.equipmentDueInDays(daysLeft!),
      if (brewsLeft != null) l10n.equipmentDueInBrews(brewsLeft!),
    ].join(' / ');
  }
}
