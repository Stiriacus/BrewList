import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/inventory.dart';
import '../../core/theme.dart';
import '../../data/models/bag.dart';
import '../../data/models/coffee.dart';
import '../../data/models/enums.dart';
import '../../data/repository.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets.dart';
import 'coffee_actions.dart';
import 'coffee_providers.dart';

/// Eigene Route für das Handy bzw. schmale Tablets.
class CoffeeDetailScreen extends ConsumerWidget {
  const CoffeeDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(coffeesProvider);
    final coffee = ref.watch(coffeeMapProvider)[id];
    return Scaffold(
      appBar: AppBar(title: Text(coffee?.name ?? context.l10n.coffeesCoffee)),
      body: AsyncBody(
        value: async,
        builder: (_) => coffee == null
            ? EmptyState(title: context.l10n.coffeesNotFound)
            : Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: CoffeeDetailPanel(coffee: coffee),
                ),
              ),
      ),
    );
  }
}

class CoffeeDetailPanel extends ConsumerWidget {
  const CoffeeDetailPanel({super.key, required this.coffee, this.compact = false});
  final Coffee coffee;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(coffeeStatsProvider)[coffee.id] ?? const CoffeeStats();
    final actions = CoffeeActions(context, ref);
    final roaster = coffee.roasterId == null ? null : ref.watch(roasterMapProvider)[coffee.roasterId];
    final t = Theme.of(context).textTheme;
    final l = context.l10n;

    return SingleChildScrollView(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AspectRatio(
          aspectRatio: compact ? 16 / 9 : 2,
          child: Stack(fit: StackFit.expand, children: [
            CoffeeImage(coffee: coffee, thumb: '800x0'),
            Positioned(
              top: 8,
              right: 8,
              child: Row(children: [
                _RoundIcon(
                  icon: coffee.isFavorite ? Icons.favorite : Icons.favorite_border,
                  tooltip: l.coffeesFavorite,
                  onTap: () => actions.toggleFavorite(coffee),
                ),
                const SizedBox(width: 6),
                _MoreMenu(coffee: coffee),
              ]),
            ),
            if (Freshness.needsWarning(coffee)) const Positioned(left: 10, top: 10, child: FreshnessBadge()),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(
              coffee.roasterName.isEmpty ? coffee.name : '${coffee.name} — ${coffee.roasterName}',
              style: t.headlineSmall,
            ),
            const SizedBox(height: 12),
            LayoutBuilder(builder: (context, c) {
              final facts = _Facts(coffee: coffee);
              final sensory = _SensoryBars(stats: stats);
              if (c.maxWidth < 330) {
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [facts, const SizedBox(height: 12), sensory]);
              }
              return IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 11, child: facts),
                  const VerticalDivider(width: 20),
                  Expanded(flex: 9, child: sensory),
                ]),
              );
            }),
            const SizedBox(height: 14),
            if (coffee.bag != null && coffee.status != CoffeeStatus.stock) ...[
              Row(children: [
                Text(l.coffeesRemaining, style: const TextStyle(fontWeight: FontWeight.w600)),
                const Spacer(),
                Text(
                  '${Fmt.num_(coffee.remainingG, decimals: 0)} g / ${Fmt.num_(coffee.bagSizeG, decimals: 0)} g',
                  style: TextStyle(
                    fontFeatures: tabular,
                    fontWeight: FontWeight.w600,
                    color: coffee.stockLevel == StockLevel.ok ? null : stockColor(coffee),
                  ),
                ),
              ]),
              const SizedBox(height: 6),
              FillBar(value: coffee.fillLevel, color: stockColor(coffee)),
              const SizedBox(height: 4),
            ],
            if (coffee.status != CoffeeStatus.empty) _FreshnessBar(coffee: coffee),
            Text(
              [
                Freshness.label(coffee),
                if (stats.brewCount > 0) l.coffeesBrewCount(stats.brewCount),
                if (stats.avgRating > 0) 'Ø ${Fmt.num_(stats.avgRating)} ★',
              ].join(' · '),
              style: t.bodySmall,
            ),
            if (coffee.tastingNotes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(spacing: 6, runSpacing: 6, children: [for (final n in coffee.tastingNotes) Tag(n, filled: true)]),
            ],
            const SizedBox(height: 16),
            _BagList(coffee: coffee),
            const SizedBox(height: 16),
            if (coffee.status == CoffeeStatus.stock)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FilledButton.icon(
                  onPressed: () => actions.open(coffee, coffee.bag!),
                  icon: const Icon(Icons.lock_open),
                  label: Text(l.coffeesOpenBag),
                ),
              ),
            FilledButton.icon(
              onPressed: () => actions.startAssistant(coffee),
              icon: const Icon(Icons.play_arrow_outlined),
              label: Text(l.coffeesStartAssistant),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => actions.logBrew(coffee),
                  icon: const Icon(Icons.edit_note),
                  label: Text(l.coffeesLog, overflow: TextOverflow.ellipsis),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => actions.addToShopping(coffee),
                  icon: const Icon(Icons.add_shopping_cart),
                  label: Text(l.coffeesBuyAgain, overflow: TextOverflow.ellipsis),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              for (final m in const [BrewMethod.v60, BrewMethod.aeropress, BrewMethod.chemex, BrewMethod.espresso])
                Tooltip(
                  message: l.coffeesStartMethodBrew(m.label),
                  child: InkWell(
                    borderRadius: KRadius.controlBr,
                    onTap: () => actions.startAssistant(coffee, method: m),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      child: Column(children: [
                        MethodIcon(m, size: 28),
                        const SizedBox(height: 4),
                        Text(m.label, style: const TextStyle(fontSize: 12)),
                      ]),
                    ),
                  ),
                ),
            ]),
            if (roaster != null) ...[
              const SizedBox(height: 12),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.storefront_outlined),
                title: Text(roaster.name),
                subtitle: Text(roaster.locationLabel),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go('/roasters?selected=${roaster.id}'),
              ),
            ],
          ]),
        ),
      ]),
    );
  }
}

/// Alle Packungen der Sorte, leere eingeklappt.
class _BagList extends ConsumerStatefulWidget {
  const _BagList({required this.coffee});
  final Coffee coffee;

  @override
  ConsumerState<_BagList> createState() => _BagListState();
}

class _BagListState extends ConsumerState<_BagList> {
  bool _showEmpty = false;
  bool _allAdjustments = false;

  @override
  Widget build(BuildContext context) {
    final coffee = widget.coffee;
    final l = context.l10n;
    final open = coffee.bags.where((b) => b.status != CoffeeStatus.empty).toList();
    final empty = coffee.bags.where((b) => b.status == CoffeeStatus.empty).toList();
    final adjustments = (ref.watch(stockAdjustmentsProvider).value ?? const []).where((a) => coffee.bagById(a.bagId) != null).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Text(l.coffeesBags, style: Theme.of(context).textTheme.titleMedium)),
        TextButton.icon(
          onPressed: () => CoffeeActions(context, ref).addBag(coffee),
          icon: const Icon(Icons.add, size: 18),
          label: Text(l.coffeesBagAdd),
        ),
      ]),
      if (open.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(l.coffeesBagsNone, style: TextStyle(fontSize: 13, color: KColors.muted)),
        ),
      for (final b in [...open, if (_showEmpty) ...empty]) _BagRow(coffee: coffee, bag: b),
      if (empty.isNotEmpty)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => setState(() => _showEmpty = !_showEmpty),
            child: Text(_showEmpty ? l.coffeesBagsHideEmpty : l.coffeesBagsShowEmpty(empty.length)),
          ),
        ),
      if (adjustments.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(l.coffeesAdjustments, style: Theme.of(context).textTheme.titleSmall),
        for (final a in _allAdjustments ? adjustments : adjustments.take(3))
          Row(children: [
            Expanded(
              child: Text(
                ['${a.amountG > 0 ? '−' : '+'}${Fmt.grams(a.amountG.abs())}', a.reason.label, if (a.adjustedAt != null) Fmt.date(a.adjustedAt), if (a.note.isNotEmpty) a.note].join(' · '),
                style: const TextStyle(fontSize: 13, fontFeatures: tabular),
              ),
            ),
            IconButton(
              tooltip: l.coffeesAdjustUndo,
              icon: const Icon(Icons.undo, size: 18),
              onPressed: () => CoffeeActions(context, ref).undoAdjustment(a),
            ),
          ]),
        if (adjustments.length > 3 && !_allAdjustments)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(onPressed: () => setState(() => _allAdjustments = true), child: Text(l.coffeesAdjustShowAll(adjustments.length))),
          ),
      ],
    ]);
  }
}

class _BagRow extends ConsumerWidget {
  const _BagRow({required this.coffee, required this.bag});
  final Coffee coffee;
  final Bag bag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final a = CoffeeActions(context, ref);
    final date = bag.roastDate != null ? Freshness.label(coffee.focus(bag)) : (bag.purchaseDate != null ? l.coffeesBoughtOn(Fmt.date(bag.purchaseDate)) : null);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [
        Icon(
          bag.isFrozen ? Icons.ac_unit : switch (bag.status) {
            CoffeeStatus.active => Icons.coffee_maker_outlined,
            CoffeeStatus.stock => Icons.inventory_2_outlined,
            CoffeeStatus.empty => Icons.archive_outlined,
          },
          size: 20,
          color: bag.status == CoffeeStatus.empty ? KColors.muted : KColors.text,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              '${bag.status.label} · ${Fmt.num_(bag.remainingG)} / ${Fmt.num_(bag.sizeG, decimals: 0)} g',
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, fontFeatures: tabular),
            ),
            Text(
              [?date, if (bag.status != CoffeeStatus.empty && Freshness.stage(coffee.focus(bag)).isNotEmpty) Freshness.stage(coffee.focus(bag)), if (bag.priceEur != null) Fmt.eur(bag.priceEur)].join(' · '),
              style: TextStyle(fontSize: 12.5, color: KColors.muted),
            ),
          ]),
        ),
        PopupMenuButton<String>(
          tooltip: l.coffeesMoreActions,
          onSelected: (v) {
            switch (v) {
              case 'open':
                a.open(coffee, bag);
              case 'empty':
                a.markEmpty(coffee, bag);
              case 'active':
                a.reactivate(coffee, bag);
              case 'adjust':
                a.adjustStock(coffee, bag);
              case 'freeze':
                a.setFrozen(coffee, bag, !bag.isFrozen);
              case 'edit':
                a.editBag(coffee, bag);
              case 'delete':
                a.deleteBag(coffee, bag);
            }
          },
          itemBuilder: (_) => [
            if (bag.status == CoffeeStatus.stock)
              PopupMenuItem(value: 'open', child: ListTile(leading: const Icon(Icons.lock_open), title: Text(l.coffeesOpenBag))),
            if (bag.status != CoffeeStatus.empty)
              PopupMenuItem(value: 'adjust', child: ListTile(leading: const Icon(Icons.exposure), title: Text(l.coffeesAdjustTitle))),
            if (bag.status != CoffeeStatus.empty)
              PopupMenuItem(
                value: 'freeze',
                child: ListTile(
                  leading: Icon(bag.isFrozen ? Icons.wb_sunny_outlined : Icons.ac_unit),
                  title: Text(bag.isFrozen ? l.coffeesThaw : l.coffeesFreeze),
                ),
              ),
            PopupMenuItem(value: 'edit', child: ListTile(leading: const Icon(Icons.edit_outlined), title: Text(l.commonEdit))),
            if (bag.status != CoffeeStatus.empty)
              PopupMenuItem(value: 'empty', child: ListTile(leading: const Icon(Icons.archive_outlined), title: Text(l.coffeesMarkEmpty)))
            else
              PopupMenuItem(value: 'active', child: ListTile(leading: const Icon(Icons.unarchive_outlined), title: Text(l.coffeesReactivate))),
            PopupMenuItem(value: 'delete', child: ListTile(leading: const Icon(Icons.delete_outline), title: Text(l.commonDelete))),
          ],
        ),
      ]),
    );
  }
}

/// Zeitstrahl der betrachteten Packung: Ruhezeit, Trinkfenster, heutiger Stand.
class _FreshnessBar extends StatelessWidget {
  const _FreshnessBar({required this.coffee});
  final Coffee coffee;

  @override
  Widget build(BuildContext context) {
    final age = Freshness.age(coffee);
    if (age == null || age < 0) return const SizedBox.shrink();
    final (from, to) = Freshness.window(coffee);
    final span = to * 1.35;
    final frozen = coffee.bag?.isFrozen ?? false;
    final stage = Freshness.stageOf(coffee);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          if (frozen) ...[Icon(Icons.ac_unit, size: 16, color: KColors.muted), const SizedBox(width: 6)],
          Expanded(child: Text(Freshness.stage(coffee), style: const TextStyle(fontWeight: FontWeight.w600))),
          Text(context.l10n.coffeesPeakWindow('$from', '$to'), style: TextStyle(fontSize: 12.5, color: KColors.muted)),
        ]),
        const SizedBox(height: 6),
        SizedBox(
          height: 14,
          child: LayoutBuilder(builder: (_, c) {
            double x(num days) => (days / span).clamp(0.0, 1.0) * c.maxWidth;
            Widget bar(double left, double right, Color color) => Positioned(
                  left: left,
                  width: right - left,
                  top: 4,
                  height: 6,
                  child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
                );
            return Stack(children: [
              bar(0, c.maxWidth, KColors.sand),
              bar(x(from), x(to), KColors.positive.withValues(alpha: 0.55)),
              Positioned(
                left: (x(age) - 7).clamp(0, c.maxWidth - 14),
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: stage == FreshStage.peak ? KColors.positive : KColors.copper,
                    shape: BoxShape.circle,
                    border: Border.all(color: KColors.surface, width: 2),
                  ),
                ),
              ),
            ]);
          }),
        ),
      ]),
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts({required this.coffee});
  final Coffee coffee;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final rows = <(IconData, String, String)>[
      (Icons.place_outlined, l.coffeesOrigin, coffee.originCountry),
      if (coffee.originRegion.isNotEmpty) (Icons.map_outlined, l.coffeesRegion, coffee.originRegion),
      (Icons.water_drop_outlined, l.coffeesProcess, coffee.process?.label ?? '–'),
      (Icons.terrain_outlined, l.coffeesAltitude, coffee.altitude),
      (Icons.local_fire_department_outlined, l.coffeesRoastLevel, coffee.roastLevel?.label ?? '–'),
      if (coffee.priceEur != null) (Icons.euro, l.coffeesPrice, '${Fmt.eur(coffee.priceEur)} / ${Fmt.num_(coffee.bagSizeG, decimals: 0)} g'),
      if (coffee.roastDate != null) (Icons.event_outlined, l.coffeesRoastDate, Fmt.date(coffee.roastDate)),
    ];
    return Column(children: [
      for (final (icon, label, value) in rows)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Icon(icon, size: 17, color: KColors.text),
            const SizedBox(width: 6),
            Text('$label:', style: TextStyle(fontSize: 13, color: KColors.muted)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                value.isEmpty ? '–' : value,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ]),
        ),
    ]);
  }
}

class _SensoryBars extends StatelessWidget {
  const _SensoryBars({required this.stats});
  final CoffeeStats stats;

  static String _level(AppLocalizations l, double v) =>
      v >= 4 ? l.coffeesLevelHigh : (v >= 2.5 ? l.coffeesLevelMedium : (v > 0 ? l.coffeesLevelLow : '–'));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (!stats.hasSensory) {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          l.coffeesSensoryEmpty,
          style: TextStyle(fontSize: 12.5, color: KColors.muted),
        ),
      );
    }
    final rows = [
      (l.coffeesAcidity, stats.acidity),
      (l.coffeesSweetness, stats.sweetness),
      (l.coffeesBody, stats.body),
      (l.coffeesBitterness, stats.bitterness),
      (l.coffeesAroma, stats.aroma),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (label, v) in rows)
        Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Text('$label:', style: TextStyle(fontSize: 12.5, color: KColors.muted)),
              const Spacer(),
              Text(_level(l, v), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
            ]),
            const SizedBox(height: 3),
            FillBar(value: v / 5, height: 5),
          ]),
        ),
    ]);
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: KColors.surface.withValues(alpha: 0.92),
        shape: const CircleBorder(),
        child: IconButton(tooltip: tooltip, onPressed: onTap, icon: Icon(icon)),
      );
}

class _MoreMenu extends ConsumerWidget {
  const _MoreMenu({required this.coffee});
  final Coffee coffee;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = CoffeeActions(context, ref);
    final l = context.l10n;
    return Material(
      color: KColors.surface.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: PopupMenuButton<String>(
        tooltip: l.coffeesMoreActions,
        icon: const Icon(Icons.more_vert),
        onSelected: (v) async {
          switch (v) {
            case 'edit':
              await a.edit(coffee);
            case 'log':
              if (context.mounted) context.go('/log?coffee=${coffee.id}');
            case 'delete':
              final router = GoRouter.of(context);
              final deleted = await a.delete(coffee);
              if (deleted && router.state.pathParameters['id'] != null) router.go('/coffees');
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'edit', child: ListTile(leading: const Icon(Icons.edit_outlined), title: Text(l.commonEdit))),
          PopupMenuItem(value: 'log', child: ListTile(leading: const Icon(Icons.history), title: Text(l.coffeesShowBrews))),
          PopupMenuItem(value: 'delete', child: ListTile(leading: const Icon(Icons.delete_outline), title: Text(l.commonDelete))),
        ],
      ),
    );
  }
}
