import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/coffee.dart';
import '../../data/models/enums.dart';
import '../../data/repository.dart';
import '../../shared/widgets.dart';
import 'coffee_form.dart';

/// Gemeinsame Aktionen für Kaffeekarten und Detailansichten.
/// Texte und Messenger werden vor jedem `await` geholt.
class CoffeeActions {
  const CoffeeActions(this.context, this.ref);
  final BuildContext context;
  final WidgetRef ref;

  BrewListRepository get _repo => ref.read(repositoryProvider);

  Future<void> _run(Future<void> Function() f, String done, {SnackBarAction? action}) async {
    final m = ScaffoldMessenger.of(context);
    try {
      await f();
      if (done.isNotEmpty) showMessage(m, done, action: action);
    } catch (e) {
      showMessage(m, 'Fehler: $e');
    }
  }

  Future<void> toggleFavorite(Coffee c) => _run(() => _repo.toggleFavorite(c), '');

  Future<void> open(Coffee c) => _run(() => _repo.openBag(c), '„${c.name}“ geöffnet');

  Future<void> markEmpty(Coffee c) => _run(() => _repo.setStatus(c, CoffeeStatus.empty), '„${c.name}“ ins Archiv verschoben');

  Future<void> reactivate(Coffee c) => _run(() => _repo.setStatus(c, CoffeeStatus.active), '„${c.name}“ wieder aktiv');

  Future<void> addToShopping(Coffee c) {
    final router = GoRouter.of(context);
    return _run(
      () => _repo.addToShoppingList(c),
      '„${c.name}“ auf die Einkaufsliste gesetzt',
      action: SnackBarAction(label: 'Anzeigen', onPressed: () => router.go('/settings')),
    );
  }

  Future<void> edit(Coffee c) => showAdaptiveModal<void>(context, builder: (_) => CoffeeFormModal(initial: c));

  Future<void> add() => showAdaptiveModal<void>(context, builder: (_) => const CoffeeFormModal());

  Future<bool> delete(Coffee c) async {
    final n = (ref.read(brewsProvider).value ?? const []).where((b) => b.coffeeId == c.id).length;
    final ok = await confirm(
      context,
      title: '„${c.name}“ löschen?',
      message: n == 0
          ? 'Die Sorte wird endgültig gelöscht.'
          : '${n == 1 ? 'Die zugehörige Brühung wird' : 'Alle $n zugehörigen Brühungen werden'} ebenfalls gelöscht '
              'und fehlen danach in Brüh-Log, Statistik und Export. '
              'Tipp: Aufgebrauchte Packungen besser ins Archiv („Leer“) verschieben – dann bleibt alles erhalten.',
    );
    if (!ok) return false;
    await _run(() => _repo.deleteCoffee(c), '„${c.name}“ gelöscht');
    return true;
  }

  void startAssistant(Coffee c, {BrewMethod? method}) =>
      context.go(Uri(path: '/brew', queryParameters: {'coffee': c.id, 'method': ?method?.api}).toString());

  void logBrew(Coffee c) => context.go('/log/new?coffee=${c.id}');
}
