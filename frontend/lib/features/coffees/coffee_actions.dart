import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/bag.dart';
import '../../data/models/coffee.dart';
import '../../data/models/enums.dart';
import '../../data/models/stock_adjustment.dart';
import '../../data/repository.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets.dart';
import 'bag_form.dart';
import 'coffee_form.dart';
import 'stock_adjust_dialog.dart';

/// Gemeinsame Aktionen für Kaffeekarten und Detailansichten.
/// Texte und Messenger werden vor jedem `await` geholt.
class CoffeeActions {
  const CoffeeActions(this.context, this.ref);
  final BuildContext context;
  final WidgetRef ref;

  BrewListRepository get _repo => ref.read(repositoryProvider);

  Future<void> _run(Future<void> Function() f, String done, {SnackBarAction? action}) async {
    final m = ScaffoldMessenger.of(context);
    final l = context.l10n;
    try {
      await f();
      if (done.isNotEmpty) showMessage(m, done, action: action);
    } catch (e) {
      showMessage(m, l.commonError('$e'));
    }
  }

  Future<void> toggleFavorite(Coffee c) => _run(() => _repo.toggleFavorite(c), '');

  Future<void> open(Coffee c, Bag b) => _run(() => _repo.setBagStatus(b, CoffeeStatus.active), context.l10n.coffeesOpened(c.name));

  Future<void> markEmpty(Coffee c, Bag b) => _run(() => _repo.setBagStatus(b, CoffeeStatus.empty), context.l10n.coffeesArchived(c.name));

  Future<void> reactivate(Coffee c, Bag b) => _run(() => _repo.setBagStatus(b, CoffeeStatus.active), context.l10n.coffeesReactivated(c.name));

  Future<void> setFrozen(Coffee c, Bag b, bool frozen) => _run(
        () => _repo.setBagFrozen(b, frozen),
        frozen ? context.l10n.coffeesFrozen(c.name) : context.l10n.coffeesThawed(c.name),
      );

  Future<void> adjustStock(Coffee c, Bag b) => showDialog<void>(context: context, builder: (_) => StockAdjustDialog(coffee: c, bag: b));

  Future<void> undoAdjustment(StockAdjustment a) => _run(() => _repo.deleteAdjustment(a), context.l10n.coffeesAdjustUndone);

  Future<void> addBag(Coffee c) => showDialog<void>(context: context, builder: (_) => BagFormDialog(coffee: c));

  Future<void> editBag(Coffee c, Bag b) => showDialog<void>(context: context, builder: (_) => BagFormDialog(coffee: c, bag: b));

  Future<void> deleteBag(Coffee c, Bag b) async {
    final l = context.l10n;
    if (!await confirm(context, title: l.coffeesBagDeleteTitle, message: l.coffeesBagDeleteMessage)) return;
    await _run(() => _repo.deleteBag(b), l.coffeesBagDeleted);
  }

  Future<void> addToShopping(Coffee c) {
    final router = GoRouter.of(context);
    final l = context.l10n;
    return _run(
      () => _repo.addToShoppingList(c),
      l.coffeesAddedToShopping(c.name),
      action: SnackBarAction(label: l.coffeesShow, onPressed: () => router.go('/settings')),
    );
  }

  Future<void> edit(Coffee c) => showAdaptiveModal<void>(context, builder: (_) => CoffeeFormModal(initial: c));

  Future<void> add() => showAdaptiveModal<void>(context, builder: (_) => const CoffeeFormModal());

  Future<bool> delete(Coffee c) async {
    final l = context.l10n;
    final n = (ref.read(brewsProvider).value ?? const []).where((b) => b.coffeeId == c.id).length;
    final ok = await confirm(
      context,
      title: l.coffeesDeleteTitle(c.name),
      message: n == 0 ? l.coffeesDeleteMessageNone : l.coffeesDeleteMessageBrews(n),
    );
    if (!ok) return false;
    await _run(() => _repo.deleteCoffee(c), l.coffeesDeleted(c.name));
    return true;
  }

  void startAssistant(Coffee c, {BrewMethod? method}) =>
      context.go(Uri(path: '/brew', queryParameters: {'coffee': c.id, 'method': ?method?.api}).toString());

  void logBrew(Coffee c) => context.go('/log/new?coffee=${c.id}');
}
