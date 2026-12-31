import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/models/coffee.dart';
import '../../data/models/enums.dart';
import '../../data/repository.dart';
import '../../data/settings_store.dart';
import '../../l10n/l10n.dart';
import '../../shared/responsive_scaffold.dart';
import '../../shared/widgets.dart';
import 'coffee_actions.dart';
import 'coffee_cards.dart';
import 'coffee_detail.dart';
import 'coffee_providers.dart';
import 'coffee_sort.dart';

enum CoffeeFilter {
  all,
  active,
  stock,
  empty,
  favorites,
  light,
  medium,
  dark;

  String get label => switch (this) {
        all => l10n.coffeesFilterAll,
        active => l10n.coffeesFilterActive,
        stock => l10n.coffeesFilterStock,
        empty => l10n.coffeesFilterEmpty,
        favorites => l10n.coffeesFilterFavorites,
        light => l10n.coffeesFilterLight,
        medium => l10n.coffeesFilterMedium,
        dark => l10n.coffeesFilterDark,
      };

  bool test(Coffee c) => switch (this) {
        all => true,
        active => c.bags.any((b) => b.status == CoffeeStatus.active),
        stock => c.bags.any((b) => b.status == CoffeeStatus.stock),
        empty => c.status == CoffeeStatus.empty,
        favorites => c.isFavorite,
        light => c.roastLevel == RoastLevel.light,
        medium => c.roastLevel == RoastLevel.medium || c.roastLevel == RoastLevel.omni,
        dark => c.roastLevel == RoastLevel.dark,
      };
}

class CoffeesScreen extends ConsumerStatefulWidget {
  const CoffeesScreen({super.key, this.roasterId, this.initialView});
  final String? roasterId;
  final String? initialView;

  @override
  ConsumerState<CoffeesScreen> createState() => _CoffeesScreenState();
}

class _CoffeesScreenState extends ConsumerState<CoffeesScreen> {
  final _search = TextEditingController();
  CoffeeFilter _filter = CoffeeFilter.all;
  late bool _shelf = widget.initialView == 'shelf';
  String? _roasterId;
  String? _selectedId;
  CoffeeSort _sort = CoffeeSort.standard;

  @override
  void initState() {
    super.initState();
    _roasterId = widget.roasterId;
  }

  @override
  void didUpdateWidget(CoffeesScreen old) {
    super.didUpdateWidget(old);
    if (old.roasterId != widget.roasterId) setState(() => _roasterId = widget.roasterId);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Coffee> _apply(List<Coffee> all) {
    final q = _search.text.trim().toLowerCase();
    return all.where((c) {
      if (_roasterId != null && c.roasterId != _roasterId) return false;
      if (!_filter.test(c)) return false;
      if (q.isEmpty) return true;
      final hay = '${c.name} ${c.roasterName} ${c.originCountry} ${c.originRegion} ${c.tastingNotes.join(' ')}'
          .toLowerCase();
      return q.split(RegExp(r'\s+')).every(hay.contains);
    }).toList()
      ..sort((a, b) => _sort.compare(a, b, ref.read(coffeeStatsProvider)));
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(coffeesProvider);
    _sort = CoffeeSort.fromName(ref.watch(settingsProvider.select((s) => s.coffeeSort)));
    final stats = ref.watch(coffeeStatsProvider);
    final wide = isWide(context);
    final actions = CoffeeActions(context, ref);
    final roaster = _roasterId == null ? null : ref.watch(roasterMapProvider)[_roasterId];
    final l = context.l10n;

    return Scaffold(
      floatingActionButton: wide
          ? null
          : FloatingActionButton(
              tooltip: l.coffeesAdd,
              onPressed: actions.add,
              child: const Icon(Icons.add),
            ),
      body: PageBody(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          PageHeader(
            title: _shelf ? l.coffeesMyStock : l.coffeesListTitle,
            trailingIcon: Icon(Icons.coffee, color: KColors.copper, size: 22),
            actions: [
              PopupMenuButton<CoffeeSort>(
                tooltip: l.coffeesSortBy(_sort.label),
                icon: Badge(isLabelVisible: _sort != CoffeeSort.standard, smallSize: 8, backgroundColor: KColors.copper, child: const Icon(Icons.sort)),
                initialValue: _sort,
                onSelected: (v) => ref.read(settingsProvider.notifier).update(ref.read(settingsProvider).copyWith(coffeeSort: v.name)),
                itemBuilder: (_) => [
                  for (final o in CoffeeSort.values)
                    CheckedPopupMenuItem(value: o, checked: o == _sort, child: Text(o.label)),
                ],
              ),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.grid_view_rounded, size: 18),
                    label: wide ? Text(l.coffeesCatalog) : null,
                    tooltip: l.coffeesCatalog,
                  ),
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.view_week_outlined, size: 18),
                    label: wide ? Text(l.coffeesShelf) : null,
                    tooltip: l.coffeesShelf,
                  ),
                ],
                selected: {_shelf},
                onSelectionChanged: (s) => setState(() => _shelf = s.first),
              ),
              if (wide)
                FilledButton.icon(
                  onPressed: actions.add,
                  icon: const Icon(Icons.add),
                  label: Text(l.coffeesAdd),
                ),
            ],
          ),
          if (roaster != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: InputChip(
                  avatar: const Icon(Icons.storefront_outlined, size: 18),
                  label: Text(l.coffeesRoasterFilter(roaster.name)),
                  onDeleted: () {
                    setState(() => _roasterId = null);
                    context.go('/coffees');
                  },
                ),
              ),
            ),
          Expanded(
            child: AsyncBody(
              value: async,
              builder: (all) {
                if (all.isEmpty) {
                  return EmptyState(
                    title: l.coffeesEmptyTitle,
                    message: l.coffeesEmptyMessage,
                    action: FilledButton.icon(onPressed: actions.add, icon: const Icon(Icons.add), label: Text(l.coffeesAdd)),
                  );
                }
                return _shelf ? _ShelfBoard(coffees: _apply(all), compare: (a, b) => _sort.compare(a, b, stats), onOpen: _open) : _catalog(all, wide);
              },
            ),
          ),
        ]),
      ),
    );
  }

  void _open(Coffee c) {
    final showPanel = MediaQuery.sizeOf(context).width >= 1000 && !_shelf;
    if (showPanel) {
      setState(() => _selectedId = c.id);
    } else {
      context.go('/coffees/${c.id}');
    }
  }

  Widget _catalog(List<Coffee> all, bool wide) {
    final list = _apply(all);
    final width = MediaQuery.sizeOf(context).width;
    final withPanel = width >= 1000;
    final selected = withPanel
        ? (list.firstWhereOrNull((c) => c.id == _selectedId) ?? list.firstOrNull)
        : null;

    final searchRow = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _SearchField(controller: _search, onChanged: () => setState(() {})),
      const SizedBox(height: 10),
      SizedBox(
        height: 44,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (final f in CoffeeFilter.values)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(f.label),
                  selected: _filter == f,
                  side: BorderSide(color: _filter == f ? KColors.copper : KColors.border),
                  onSelected: (_) => setState(() => _filter = f),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
    ]);

    final grid = list.isEmpty
        ? EmptyState(title: context.l10n.coffeesNoResults, message: context.l10n.coffeesNoResultsMessage)
        : LayoutBuilder(builder: (context, c) {
            final cols = wide ? (c.maxWidth / 330).floor().clamp(1, 4) : 1;
            return GridView.builder(
              padding: const EdgeInsets.only(bottom: 88),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 168,
              ),
              itemCount: list.length,
              itemBuilder: (_, i) => CoffeeCard(
                coffee: list[i],
                selected: selected?.id == list[i].id,
                onTap: () => _open(list[i]),
              ),
            );
          });

    if (!withPanel) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [searchRow, Expanded(child: grid)]);
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [searchRow, Expanded(child: grid)])),
      const SizedBox(width: 16),
      SizedBox(
        width: width >= 1300 ? 420 : 360,
        child: selected == null
            ? const SizedBox.shrink()
            : Panel(
                padding: EdgeInsets.zero,
                child: CoffeeDetailPanel(key: ValueKey(selected.id), coffee: selected, compact: true),
              ),
      ),
    ]);
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});
  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: (_) => onChanged(),
            decoration: InputDecoration(
              hintText: context.l10n.coffeesSearchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: controller.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: context.l10n.coffeesClearSearch,
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        controller.clear();
                        onChanged();
                      },
                    ),
            ),
          ),
        ),
      ]);
}

/// 3-Spalten-Board (Tablet/Desktop) bzw. Tabs (Handy).
class _ShelfBoard extends StatelessWidget {
  const _ShelfBoard({required this.coffees, required this.compare, required this.onOpen});
  final List<Coffee> coffees;
  final Comparator<Coffee> compare;
  final ValueChanged<Coffee> onOpen;

  // (Status, Spaltentitel, Kurzname für Tabs, Icon)
  static List<(CoffeeStatus, String, String, IconData)> _columns(AppLocalizations l) => [
        (CoffeeStatus.active, l.coffeesShelfActive, l.coffeesShelfActiveShort, Icons.coffee_maker_outlined),
        (CoffeeStatus.stock, l.coffeesShelfStock, l.coffeesShelfStockShort, Icons.inventory_2_outlined),
        (CoffeeStatus.empty, l.coffeesShelfEmpty, l.coffeesShelfEmptyShort, Icons.archive_outlined),
      ];

  /// Eine Karte je Packung; leere Packungen nur, wenn die Sorte sonst nichts
  /// mehr hat (je Sorte höchstens eine).
  List<Coffee> _of(CoffeeStatus s) => [
        for (final c in coffees)
          if (s == CoffeeStatus.empty) ...[if (c.status == CoffeeStatus.empty) c]
          else
            for (final b in c.bags)
              if (b.status == s) c.focus(b),
      ]..sort(compare);

  Widget _list(AppLocalizations l, CoffeeStatus s) {
    final items = _of(s);
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(l.coffeesNoBags, textAlign: TextAlign.center, style: TextStyle(color: KColors.muted)),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) => ShelfCard(coffee: items[i], onTap: () => onOpen(items[i])),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final columns = _columns(l);
    if (!isWide(context)) {
      return DefaultTabController(
        length: 3,
        child: Column(children: [
          TabBar(tabs: [
            for (final (s, _, short, _) in columns) Tab(text: '$short (${_of(s).length})'),
          ]),
          const SizedBox(height: 10),
          Expanded(child: TabBarView(children: [for (final (s, _, _, _) in columns) _list(l, s)])),
        ]),
      );
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final (i, (s, label, _, icon)) in columns.indexed) ...[
        if (i > 0) const SizedBox(width: 14),
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 12, 10, 0),
            decoration: BoxDecoration(color: KColors.surfaceAlt.withValues(alpha: 0.5), borderRadius: KRadius.surfaceBr),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                child: Row(children: [
                  Icon(icon, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: KColors.surface, borderRadius: KRadius.controlBr),
                    child: Text('${_of(s).length}', style: const TextStyle(fontWeight: FontWeight.w600, fontFeatures: tabular)),
                  ),
                ]),
              ),
              Expanded(child: _list(l, s)),
            ]),
          ),
        ),
      ],
    ]);
  }
}
