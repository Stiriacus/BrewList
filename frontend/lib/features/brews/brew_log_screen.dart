import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models/brew.dart';
import '../../data/models/enums.dart';
import '../../data/models/equipment.dart';
import '../../data/repository.dart';
import '../../l10n/l10n.dart';
import '../../shared/responsive_scaffold.dart';
import '../../shared/widgets.dart';
import 'brew_detail_screen.dart';
import 'brew_filter.dart';

class BrewLogScreen extends ConsumerStatefulWidget {
  const BrewLogScreen({super.key, this.coffeeId});
  final String? coffeeId;

  @override
  ConsumerState<BrewLogScreen> createState() => _BrewLogScreenState();
}

class _BrewLogScreenState extends ConsumerState<BrewLogScreen> {
  late String? _coffeeId = widget.coffeeId;
  BrewMethod? _method;
  double _minRating = 0;
  String? _selectedId;
  final _search = TextEditingController();
  DateTimeRange? _period;
  String? _periodLabel;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _pickPeriod(_Period p) async {
    final now = DateTime.now();
    final range = switch (p) {
      _Period.all => null,
      _Period.week => DateTimeRange(start: now.subtract(const Duration(days: 6)), end: now),
      _Period.month => DateTimeRange(start: now.subtract(const Duration(days: 29)), end: now),
      _Period.year => DateTimeRange(start: DateTime(now.year), end: now),
      _Period.custom => await showDateRangePicker(
          context: context,
          firstDate: DateTime(2000),
          lastDate: now,
          initialDateRange: _period,
        ),
    };
    if (!mounted || (p == _Period.custom && range == null)) return;
    setState(() {
      _period = range;
      _periodLabel = switch (p) {
        _Period.all => null,
        _Period.custom => '${Fmt.date(range!.start)} – ${Fmt.date(range.end)}',
        _ => p.label,
      };
    });
  }

  @override
  void didUpdateWidget(BrewLogScreen old) {
    super.didUpdateWidget(old);
    if (old.coffeeId != widget.coffeeId) setState(() => _coffeeId = widget.coffeeId);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(brewsProvider);
    final coffees = ref.watch(coffeeMapProvider);
    final recipes = ref.watch(recipeMapProvider);
    final equipment = {for (final e in ref.watch(equipmentProvider).value ?? const <Equipment>[]) e.id: e.name};
    final width = MediaQuery.sizeOf(context).width;
    final split = width >= 960;
    final l = context.l10n;

    return Scaffold(
      floatingActionButton: isWide(context)
          ? null
          : FloatingActionButton(
              tooltip: l.brewsLogBrew,
              onPressed: () => context.go(_coffeeId == null ? '/log/new' : '/log/new?coffee=$_coffeeId'),
              child: const Icon(Icons.add),
            ),
      body: PageBody(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          PageHeader(
            title: l.brewsLogTitle,
            trailingIcon: Icon(Icons.menu_book, color: KColors.copper, size: 22),
            actions: [
              if (isWide(context))
                FilledButton.icon(
                  onPressed: () => context.go(_coffeeId == null ? '/log/new' : '/log/new?coffee=$_coffeeId'),
                  icon: const Icon(Icons.add),
                  label: Text(l.brewsLogBrew),
                ),
            ],
          ),
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: l.brewsSearchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(tooltip: l.brewsClearSearch, icon: const Icon(Icons.close), onPressed: () => setState(_search.clear)),
            ),
          ),
          const SizedBox(height: 10),
          _filters(),
          const SizedBox(height: 12),
          Expanded(
            child: AsyncBody(
              value: async,
              builder: (all) {
                final list = BrewFilter(
                  query: _search.text,
                  coffeeId: _coffeeId,
                  method: _method,
                  minRating: _minRating,
                  from: _period?.start,
                  to: _period?.end,
                ).apply(all, text: (b) => [
                  ?coffees[b.coffeeId]?.name,
                  ?coffees[b.coffeeId]?.roasterName,
                  ?recipes[b.recipeId]?.name,
                  for (final id in b.equipmentIds) ?equipment[id],
                ]);
                if (all.isEmpty) {
                  return EmptyState(
                    title: l.brewsEmptyTitle,
                    message: l.brewsEmptyMessage,
                    action: FilledButton.icon(
                      onPressed: () => context.go('/brew'),
                      icon: const Icon(Icons.timer_outlined),
                      label: Text(l.brewsToAssistant),
                    ),
                  );
                }
                if (list.isEmpty) return EmptyState(title: l.brewsNoMatchesTitle, message: l.brewsNoMatchesMessage);

                final selected = split ? (list.firstWhereOrNull((b) => b.id == _selectedId) ?? list.first) : null;
                final history = ListView.separated(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => BrewListCard(
                    brew: list[i],
                    selected: selected?.id == list[i].id,
                    onTap: () => split ? setState(() => _selectedId = list[i].id) : context.go('/log/${list[i].id}'),
                  ),
                );
                if (!split) return history;
                return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: width >= 1300 ? 440 : 380, child: history),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Panel(
                      padding: EdgeInsets.zero,
                      child: BrewDetailPanel(key: ValueKey(selected!.id), brew: selected),
                    ),
                  ),
                ]);
              },
            ),
          ),
        ]),
      ),
    );
  }

  Widget _filters() {
    final coffeeList = ref.watch(coffeesProvider).value ?? const [];
    final l = context.l10n;
    return Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
      _FilterMenu<String?>(
        icon: Icons.coffee_outlined,
        label: _coffeeId == null ? l.brewsFilterAllCoffees : (ref.watch(coffeeMapProvider)[_coffeeId]?.name ?? l.brewsFilterCoffee),
        active: _coffeeId != null,
        items: [(null, l.brewsFilterAllCoffees), for (final c in coffeeList) (c.id, c.name)],
        onSelected: (v) => setState(() => _coffeeId = v),
      ),
      _FilterMenu<BrewMethod?>(
        icon: Icons.filter_alt_outlined,
        label: _method?.label ?? l.brewsFilterAllMethods,
        active: _method != null,
        items: [(null, l.brewsFilterAllMethods), for (final m in BrewMethod.values) (m, m.label)],
        onSelected: (v) => setState(() => _method = v),
      ),
      _FilterMenu<double>(
        icon: Icons.star_outline_rounded,
        label: _minRating == 0 ? l.brewsFilterAnyRating : l.brewsFilterMinRating(Fmt.num_(_minRating)),
        active: _minRating > 0,
        items: [(0.0, l.brewsFilterAnyRating), for (final r in const [3.0, 3.5, 4.0, 4.5]) (r, l.brewsFilterMinRating(Fmt.num_(r)))],
        onSelected: (v) => setState(() => _minRating = v),
      ),
      _FilterMenu<_Period>(
        icon: Icons.date_range_outlined,
        label: _periodLabel ?? l.brewsPeriodAll,
        active: _period != null,
        items: [for (final p in _Period.values) (p, p.label)],
        onSelected: _pickPeriod,
      ),
    ]);
  }
}

enum _Period {
  all,
  week,
  month,
  year,
  custom;

  String get label => switch (this) {
        all => l10n.brewsPeriodAll,
        week => l10n.brewsPeriodDays('7'),
        month => l10n.brewsPeriodDays('30'),
        year => l10n.brewsPeriodYear,
        custom => l10n.brewsPeriodCustom,
      };
}

class _FilterMenu<T> extends StatelessWidget {
  const _FilterMenu({required this.icon, required this.label, required this.active, required this.items, required this.onSelected});
  final IconData icon;
  final String label;
  final bool active;
  final List<(T, String)> items;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => PopupMenuButton<int>(
        tooltip: label,
        onSelected: (i) => onSelected(items[i].$1),
        itemBuilder: (_) => [for (final (i, (_, l)) in items.indexed) PopupMenuItem(value: i, child: Text(l))],
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: active ? KColors.copperTint : KColors.surface,
            borderRadius: KRadius.pillBr,
            border: Border.all(color: active ? KColors.copper : KColors.border),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 18),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 200),
              child: Text(label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5)),
            ),
            const Icon(Icons.arrow_drop_down),
          ]),
        ),
      );
}

/// Eintrag der Historie: Datum, Sorte, Methode, Mahlgrad, Zeit, Sterne.
class BrewListCard extends ConsumerWidget {
  const BrewListCard({super.key, required this.brew, required this.selected, required this.onTap});
  final Brew brew;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coffee = ref.watch(coffeeMapProvider)[brew.coffeeId];
    final t = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: selected ? KColors.selectedSurface : KColors.surface,
        borderRadius: KRadius.surfaceBr,
        border: Border.all(color: selected ? KColors.copper : KColors.border, width: selected ? 2 : 1),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: KRadius.surfaceBr,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: KColors.background, borderRadius: KRadius.controlBr),
                alignment: Alignment.center,
                child: MethodIcon(brew.method, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(Fmt.weekdayTime(brew.brewedAt), style: t.bodySmall?.copyWith(fontFeatures: tabular)),
                  Text(coffee?.name ?? context.l10n.brewsDeletedCoffee,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: t.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    [
                      // Wichtigstes zuerst; die (lange) Mühle darf abgeschnitten werden.
                      brew.method.label,
                      if (brew.doseG > 0) Fmt.grams(brew.doseG),
                      if (brew.brewTimeSec != null) '${Fmt.duration(brew.brewTimeSec)} min',
                      if (brew.grindLabel.isNotEmpty) brew.grindLabel,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodySmall,
                  ),
                ]),
              ),
              const SizedBox(width: 8),
              if (brew.rating > 0) RatingStars(brew.rating, size: 15),
            ]),
          ),
        ),
      ),
    );
  }
}
