import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/inventory.dart';
import '../../core/theme.dart';
import '../../data/models/coffee.dart';
import '../../data/models/enums.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets.dart';
import 'coffee_actions.dart';
import 'coffee_providers.dart';

/// Katalogkarte wie im Mockup: Name, Röstgrad, Noten, Preis und Bewertung.
class CoffeeCard extends ConsumerWidget {
  const CoffeeCard({super.key, required this.coffee, required this.selected, required this.onTap});
  final Coffee coffee;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(coffeeStatsProvider)[coffee.id] ?? const CoffeeStats();
    final empty = coffee.status == CoffeeStatus.empty;
    final t = Theme.of(context).textTheme;
    final l = context.l10n;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: selected ? KColors.selectedSurface : KColors.surface,
        borderRadius: KRadius.surfaceBr,
        border: Border.all(color: selected ? KColors.copper : KColors.border, width: selected ? 2 : 1),
        boxShadow: selected ? KShadow.pressed : KShadow.card,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: KRadius.surfaceBr,
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(selected ? 13 : 14, selected ? 11 : 12, 6, selected ? 11 : 12),
            child: Opacity(
              opacity: empty ? 0.6 : 1,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(coffee.name,
                          maxLines: 2, overflow: TextOverflow.ellipsis, style: t.titleLarge?.copyWith(height: 1.2)),
                    ),
                  ),
                  IconButton(
                    tooltip: coffee.isFavorite ? l.coffeesFavoriteRemove : l.coffeesFavoriteAdd,
                    onPressed: () => CoffeeActions(context, ref).toggleFavorite(coffee),
                    icon: Icon(coffee.isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: coffee.isFavorite ? KColors.text : KColors.text),
                  ),
                ]),
                Text(
                  [coffee.roastLevel?.longLabel, if (coffee.roasterName.isNotEmpty) coffee.roasterName]
                      .whereType<String>()
                      .join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodySmall,
                ),
                const SizedBox(height: 8),
                if (coffee.tastingNotes.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(l.coffeesNotes(coffee.tastingNotes.join(', ')),
                        maxLines: 2, overflow: TextOverflow.ellipsis, style: t.bodyMedium?.copyWith(height: 1.3)),
                  ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Row(children: [
                    if (Freshness.needsWarning(coffee)) ...[const FreshnessBadge(compact: true), const SizedBox(width: 6)],
                    if (empty)
                      Tag(l.coffeesUsedUp)
                    else if (coffee.priceEur != null)
                      Text.rich(TextSpan(children: [
                        TextSpan(
                          text: Fmt.eur(coffee.priceEur),
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, fontFeatures: tabular),
                        ),
                        TextSpan(text: ' / ${Fmt.num_(coffee.bagSizeG, decimals: 0)}g', style: t.bodySmall),
                      ]))
                    else
                      Text(
                        l.coffeesGramsLeft(Fmt.num_(coffee.remainingG, decimals: 0)),
                        style: t.bodySmall?.copyWith(
                          color: coffee.stockLevel == StockLevel.ok ? null : stockColor(coffee),
                          fontWeight: coffee.stockLevel == StockLevel.ok ? null : FontWeight.w600,
                        ),
                      ),
                    const Spacer(),
                    if (stats.avgRating > 0) ...[
                      RatingStars(stats.avgRating, showValue: true, size: 16),
                      const SizedBox(width: 4),
                      Text('(${stats.brewCount})', style: t.bodySmall),
                    ],
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Karte im Regal-Board (Aktiv / Vorrat / Archiv).
class ShelfCard extends ConsumerWidget {
  const ShelfCard({super.key, required this.coffee, required this.onTap});
  final Coffee coffee;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final actions = CoffeeActions(context, ref);
    final days = Freshness.daysSinceRoast(coffee);
    final l = context.l10n;

    return Panel(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: KRadius.surfaceBr,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ClipRRect(
                borderRadius: KRadius.controlBr,
                child: SizedBox(width: 56, height: 56, child: CoffeeImage(coffee: coffee)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(coffee.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: t.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    [coffee.roasterName, coffee.roastLevel?.label].where((e) => e != null && e.isNotEmpty).join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodySmall,
                  ),
                ]),
              ),
              if (Freshness.needsWarning(coffee)) const FreshnessBadge(compact: true),
            ]),
            const SizedBox(height: 12),
            switch (coffee.status) {
              CoffeeStatus.active => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  FillBar(value: coffee.fillLevel, color: stockColor(coffee)),
                  const SizedBox(height: 6),
                  Row(children: [
                    Text(
                      l.coffeesShelfRemaining(Fmt.num_(coffee.remainingG, decimals: 0), Fmt.num_(coffee.bagSizeG, decimals: 0)),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, fontFeatures: tabular),
                    ),
                    const Spacer(),
                    Text(Freshness.stage(coffee), style: t.bodySmall),
                  ]),
                  const SizedBox(height: 2),
                  Text(Freshness.label(coffee), style: t.bodySmall),
                ]),
              CoffeeStatus.stock => Row(children: [
                  Icon(Icons.inventory_2_outlined, size: 18, color: KColors.muted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${Fmt.num_(coffee.bagSizeG, decimals: 0)} g · ${days == null ? l.coffeesSealed : Freshness.label(coffee)}',
                      style: t.bodySmall,
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => actions.open(coffee, coffee.bag!),
                    icon: const Icon(Icons.lock_open, size: 18),
                    label: Text(l.coffeesOpen),
                  ),
                ]),
              CoffeeStatus.empty => Row(children: [
                  Expanded(
                    child: Text(
                      coffee.purchaseDate == null ? l.coffeesUsedUp : l.coffeesBoughtOn(Fmt.date(coffee.purchaseDate)),
                      style: t.bodySmall,
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => actions.addToShopping(coffee),
                    icon: const Icon(Icons.add_shopping_cart, size: 18),
                    label: Text(l.coffeesReorder),
                  ),
                ]),
            },
          ]),
        ),
      ),
    );
  }
}
