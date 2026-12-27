import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/models/coffee.dart';
import '../../data/models/enums.dart';
import '../../data/repository.dart';
import '../../shared/responsive_scaffold.dart';
import '../../shared/widgets.dart';
import 'coffee_actions.dart';
import 'coffee_cards.dart';
import 'coffee_detail.dart';

enum CoffeeFilter {
  all('Alle'),
  active('Aktiv'),
  stock('Vorrat'),
  empty('Leer'),
  favorites('Favoriten'),
  light('Hell'),
  medium('Mittel'),
  dark('Dunkel');

  const CoffeeFilter(this.label);
  final String label;

  bool test(Coffee c) => switch (this) {
        all => true,
        active => c.status == CoffeeStatus.active,
        stock => c.status == CoffeeStatus.stock,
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
      ..sort((a, b) {
        // Aktiv vor Vorrat vor Leer, Favoriten zuerst.
        final s = a.status.index.compareTo(b.status.index);
        if (s != 0) return s;
        if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(coffeesProvider);
    final wide = isWide(context);
    final actions = CoffeeActions(context, ref);
    final roaster = _roasterId == null ? null : ref.watch(roasterMapProvider)[_roasterId];

    return Scaffold(
      floatingActionButton: wide
          ? null
          : FloatingActionButton(
              tooltip: 'Kaffee hinzufügen',
              onPressed: actions.add,
              child: const Icon(Icons.add),
            ),
      body: PageBody(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          PageHeader(
            title: _shelf ? 'Mein Vorrat' : 'Kaffeeliste',
            trailingIcon: const Icon(Icons.coffee, color: KColors.copper, size: 22),
            actions: [
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.grid_view_rounded, size: 18),
                    label: wide ? const Text('Katalog') : null,
                    tooltip: 'Katalog',
                  ),
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.view_week_outlined, size: 18),
                    label: wide ? const Text('Regal') : null,
                    tooltip: 'Regal',
                  ),
                ],
                selected: {_shelf},
                onSelectionChanged: (s) => setState(() => _shelf = s.first),
              ),
              if (wide)
                FilledButton.icon(
                  onPressed: actions.add,
                  icon: const Icon(Icons.add),
                  label: const Text('Kaffee hinzufügen'),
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
                  label: Text('Rösterei: ${roaster.name}'),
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
                    title: 'Noch keine Kaffees',
                    message: 'Lege deine erste Packung an – aus der Liste importieren oder manuell erfassen.',
                    action: FilledButton.icon(onPressed: actions.add, icon: const Icon(Icons.add), label: const Text('Kaffee hinzufügen')),
                  );
                }
                return _shelf ? _ShelfBoard(coffees: _apply(all), onOpen: _open) : _catalog(all, wide);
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
        ? const EmptyState(title: 'Keine Treffer', message: 'Suchbegriff oder Filter anpassen.')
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
              hintText: 'Kaffeesorte, Herkunft oder Rösterei suchen…',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: controller.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Suche leeren',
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
  const _ShelfBoard({required this.coffees, required this.onOpen});
  final List<Coffee> coffees;
  final ValueChanged<Coffee> onOpen;

  static const _columns = [
    (CoffeeStatus.active, 'Geöffnet / Aktiv', Icons.coffee_maker_outlined),
    (CoffeeStatus.stock, 'Ungeöffnet / Vorrat', Icons.inventory_2_outlined),
    (CoffeeStatus.empty, 'Aufgebraucht / Archiv', Icons.archive_outlined),
  ];

  List<Coffee> _of(CoffeeStatus s) => coffees.where((c) => c.status == s).toList();

  Widget _list(CoffeeStatus s) {
    final items = _of(s);
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text('Keine Packungen', textAlign: TextAlign.center, style: TextStyle(color: KColors.muted)),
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
    if (!isWide(context)) {
      return DefaultTabController(
        length: 3,
        child: Column(children: [
          TabBar(tabs: [
            for (final (s, label, _) in _columns) Tab(text: '${label.split(' / ').last} (${_of(s).length})'),
          ]),
          const SizedBox(height: 10),
          Expanded(child: TabBarView(children: [for (final (s, _, _) in _columns) _list(s)])),
        ]),
      );
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final (i, (s, label, icon)) in _columns.indexed) ...[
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
              Expanded(child: _list(s)),
            ]),
          ),
        ),
      ],
    ]);
  }
}
