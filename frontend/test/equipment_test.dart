import 'package:brewlist/data/models/brew.dart';
import 'package:brewlist/data/models/equipment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 30, 9);
  const grinder = Equipment(id: 'g', name: 'Comandante C40', type: EquipmentType.grinder);
  MaintenanceState state({int days = 0, int brews = 0, DateTime? last, List<Brew> log = const []}) => MaintenanceState.of(
        MaintenanceTask(equipmentId: 'g', title: 'Reinigen', intervalDays: days, intervalBrews: brews, lastDoneAt: last),
        grinder,
        log,
        now: now,
      );

  test('fällig nach Tagen', () {
    expect(state(days: 30, last: DateTime(2026, 12, 1, 23)).daysLeft, 1);
    expect(state(days: 30, last: DateTime(2026, 12, 1, 23)).isDue, isFalse);
    expect(state(days: 30, last: DateTime(2026, 11, 30)).isDue, isTrue);
    expect(state(days: 30).isDue, isTrue);
  });

  test('fällig nach Brühungen: Gerät gewählt oder Mühle als Text, nur seit der letzten Wartung', () {
    final log = [
      Brew(coffeeId: 'c', brewedAt: DateTime(2026, 12, 20), equipmentIds: const ['g']),
      Brew(coffeeId: 'c', brewedAt: DateTime(2026, 12, 21), grinder: 'comandante c40 '),
      Brew(coffeeId: 'c', brewedAt: DateTime(2026, 12, 22), grinder: 'Niche Zero'),
      Brew(coffeeId: 'c', brewedAt: DateTime(2026, 12, 1), equipmentIds: const ['g']),
    ];
    final last = DateTime(2026, 12, 10);
    expect(state(brews: 3, last: last, log: log).brewsLeft, 1);
    expect(state(brews: 2, last: last, log: log).isDue, isTrue);
    // Was zuerst erreicht ist, zählt.
    expect(state(days: 100, brews: 2, last: last, log: log).isDue, isTrue);
  });
}
