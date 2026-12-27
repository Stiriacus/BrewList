import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../core/geo.dart';
import '../../core/theme.dart';
import '../../data/geolocation.dart';
import '../../data/models/coffee.dart';
import '../../data/models/roaster.dart';
import '../../data/pb_client.dart';
import '../../data/repository.dart';
import '../../l10n/l10n.dart';
import '../../shared/responsive_scaffold.dart';
import '../../shared/widgets.dart';
import 'roaster_form.dart';
import 'roaster_map.dart';

class RoastersScreen extends ConsumerStatefulWidget {
  const RoastersScreen({super.key, this.selectedId});
  final String? selectedId;

  @override
  ConsumerState<RoastersScreen> createState() => _RoastersScreenState();
}

class _RoastersScreenState extends ConsumerState<RoastersScreen> {
  final _q = TextEditingController();
  late String? _selectedId = widget.selectedId;

  @override
  void didUpdateWidget(RoastersScreen old) {
    super.didUpdateWidget(old);
    if (widget.selectedId != null && widget.selectedId != old.selectedId) setState(() => _selectedId = widget.selectedId);
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  List<Roaster> _filter(List<Roaster> all) {
    final q = _q.text.trim().toLowerCase();
    final loc = ref.watch(userLocationProvider);
    final list = q.isEmpty
        ? [...all]
        : all.where((r) => '${r.name} ${r.city} ${r.country} ${r.focus}'.toLowerCase().contains(q)).toList();
    if (loc != null) {
      double d(Roaster r) =>
          r.hasLocation ? distanceKm(loc.latitude, loc.longitude, r.latitude!, r.longitude!) : double.infinity;
      list.sort((a, b) {
        final c = d(a).compareTo(d(b));
        return c != 0 ? c : a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    }
    return list;
  }

  Future<void> _add() async {
    final saved = await showAdaptiveModal<Roaster>(context, builder: (_) => const RoasterForm());
    // Die neue Rösterei direkt auswählen.
    if (saved != null && mounted) setState(() => _selectedId = saved.id);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(roastersProvider);
    final width = MediaQuery.sizeOf(context).width;
    final threeCol = width >= 1000;
    final l = context.l10n;

    return Scaffold(
      floatingActionButton: isWide(context) ? null : FloatingActionButton(tooltip: l.roastersAdd, onPressed: _add, child: const Icon(Icons.add)),
      body: PageBody(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          PageHeader(
            title: l.roastersTitle,
            trailingIcon: const Icon(Icons.public, color: KColors.copper, size: 22),
            actions: [
              if (isWide(context)) FilledButton.icon(onPressed: _add, icon: const Icon(Icons.add), label: Text(l.roastersRoaster)),
            ],
          ),
          Expanded(
            child: AsyncBody(
              value: async,
              builder: (all) {
                final list = _filter(all);
                final selected = all.firstWhereOrNull((r) => r.id == _selectedId) ?? (threeCol ? list.firstOrNull : null);
                final map = RoasterMap(
                  roasters: all,
                  selectedId: selected?.id,
                  onSelect: (r) => threeCol ? setState(() => _selectedId = r.id) : context.go('/roasters/${r.id}'),
                );
                final listView = _RoasterList(
                  roasters: list,
                  selectedId: selected?.id,
                  search: _q,
                  onSearch: () => setState(() {}),
                  onTap: (r) => threeCol ? setState(() => _selectedId = r.id) : context.go('/roasters/${r.id}'),
                );

                if (threeCol) {
                  return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Expanded(child: map),
                    const SizedBox(width: 16),
                    SizedBox(width: width >= 1300 ? 340 : 300, child: listView),
                    const SizedBox(width: 16),
                    SizedBox(
                      width: width >= 1300 ? 400 : 340,
                      child: selected == null
                          ? Panel(child: Center(child: Text(l.roastersSelectPrompt)))
                          : Panel(padding: EdgeInsets.zero, child: RoasterProfile(key: ValueKey(selected.id), roaster: selected)),
                    ),
                  ]);
                }
                return DefaultTabController(
                  length: 2,
                  child: Column(children: [
                    TabBar(tabs: [Tab(text: l.roastersTabMap, icon: const Icon(Icons.map_outlined)), Tab(text: l.roastersTabList, icon: const Icon(Icons.list))]),
                    const SizedBox(height: 12),
                    Expanded(
                      child: TabBarView(
                        physics: const NeverScrollableScrollPhysics(),
                        children: [map, listView],
                      ),
                    ),
                  ]),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}

class _RoasterList extends ConsumerWidget {
  const _RoasterList({required this.roasters, required this.selectedId, required this.search, required this.onSearch, required this.onTap});
  final List<Roaster> roasters;
  final String? selectedId;
  final TextEditingController search;
  final VoidCallback onSearch;
  final ValueChanged<Roaster> onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = ref.watch(userLocationProvider);
    final locCtl = ref.read(userLocationProvider.notifier);
    final l = context.l10n;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(
        controller: search,
        onChanged: (_) => onSearch(),
        decoration: InputDecoration(hintText: l.roastersSearchHint, prefixIcon: const Icon(Icons.search)),
      ),
      if (loc == null && locCtl.isSupported)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () async {
              final m = ScaffoldMessenger.of(context);
              final err = await locCtl.request();
              if (err != null) showMessage(m, err);
            },
            icon: const Icon(Icons.my_location, size: 18),
            label: Text(l.roastersShowDistance),
          ),
        )
      else
        const SizedBox(height: 10),
      Expanded(
        child: roasters.isEmpty
            ? Center(child: Text(l.roastersEmpty, style: const TextStyle(color: KColors.muted)))
            : ListView.separated(
                padding: const EdgeInsets.only(bottom: 88),
                itemCount: roasters.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final r = roasters[i];
                  final sel = r.id == selectedId;
                  final dist = loc != null && r.hasLocation
                      ? distanceKm(loc.latitude, loc.longitude, r.latitude!, r.longitude!)
                      : null;
                  return Container(
                    decoration: BoxDecoration(
                      color: sel ? const Color(0xFFFFFBF7) : KColors.surface,
                      borderRadius: KRadius.surfaceBr,
                      border: Border.all(color: sel ? KColors.copper : KColors.border, width: sel ? 2 : 1),
                    ),
                    child: ListTile(
                      shape: RoundedRectangleBorder(borderRadius: KRadius.surfaceBr),
                      onTap: () => onTap(r),
                      leading: const Icon(Icons.location_on_outlined),
                      title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text([r.locationLabel, if (dist != null) '${Fmt.num_(dist, decimals: dist < 10 ? 1 : 0)} km'].where((e) => e.isNotEmpty).join(' · ')),
                        if (r.focus.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Tag(r.focus)),
                      ]),
                    ),
                  );
                },
              ),
      ),
    ]);
  }
}

class RoasterDetailScreen extends ConsumerWidget {
  const RoasterDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(roasterMapProvider)[id];
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(r?.name ?? l.roastersRoaster)),
      body: AsyncBody(
        value: ref.watch(roastersProvider),
        builder: (_) => r == null
            ? EmptyState(title: l.roastersNotFound)
            : Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: RoasterProfile(roaster: r)),
              ),
      ),
    );
  }
}

/// Deep-Dive-Profil: Foto, Philosophie, Website, eigene Kaffees.
class RoasterProfile extends ConsumerWidget {
  const RoasterProfile({super.key, required this.roaster});
  final Roaster roaster;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final m = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final l = context.l10n;
    if (!await confirm(context, title: l.roastersDeleteConfirmTitle(roaster.name), message: l.roastersDeleteConfirmMessage)) return;
    try {
      await ref.read(repositoryProvider).deleteRoaster(roaster);
      if (router.state.pathParameters['id'] != null) router.go('/roasters');
      showMessage(m, l.roastersDeleted);
    } catch (e) {
      showMessage(m, l.commonError('$e'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coffees = (ref.watch(coffeesProvider).value ?? const <Coffee>[])
        .where((c) => c.roasterId == roaster.id || (c.roasterId == null && c.roasterName.toLowerCase() == roaster.name.toLowerCase()))
        .toList();
    final url = fileUrl(ref.watch(serverUrlProvider), roaster.collectionId, roaster.id, roaster.image, thumb: '800x0');
    final t = Theme.of(context).textTheme;
    final l = context.l10n;

    return SingleChildScrollView(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AspectRatio(
          aspectRatio: 2.2,
          child: NetworkOrPlaceholder(url: url, placeholder: 'assets/images/roaster_placeholder.svg'),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Text(roaster.name, style: t.headlineSmall)),
              IconButton(
                tooltip: l.commonEdit,
                onPressed: () => showAdaptiveModal<void>(context, builder: (_) => RoasterForm(initial: roaster)),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(tooltip: l.commonDelete, onPressed: () => _delete(context, ref), icon: const Icon(Icons.delete_outline)),
            ]),
            Row(children: [
              const Icon(Icons.location_on_outlined, size: 18),
              const SizedBox(width: 4),
              Expanded(child: Text(roaster.locationLabel.isEmpty ? l.roastersLocationUnknown : roaster.locationLabel)),
            ]),
            if (roaster.focus.isNotEmpty) ...[const SizedBox(height: 8), Align(alignment: Alignment.centerLeft, child: Tag(roaster.focus, filled: true))],
            if (roaster.philosophy.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(l.roastersPhilosophy, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(roaster.philosophy, style: const TextStyle(height: 1.4)),
            ],
            if (roaster.website.isNotEmpty) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => launchUrl(Uri.parse(roaster.website), webOnlyWindowName: '_blank'),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: Text(Uri.tryParse(roaster.website)?.host ?? roaster.website),
                ),
              ),
            ],
            const SizedBox(height: 14),
            const Divider(),
            const SizedBox(height: 10),
            Text(l.roastersMyCoffees('${coffees.length}'), style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            if (coffees.isEmpty)
              Text(l.roastersNoCoffees, style: const TextStyle(color: KColors.muted))
            else
              for (final c in coffees)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: ClipRRect(borderRadius: KRadius.controlBr, child: SizedBox(width: 44, height: 44, child: CoffeeImage(coffee: c))),
                  title: Text(c.name),
                  subtitle: Text('${c.status.label} · ${Fmt.num_(c.remainingG, decimals: 0)} g'),
                  onTap: () => context.go('/coffees/${c.id}'),
                ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => context.go('/coffees?roaster=${roaster.id}'),
              icon: const Icon(Icons.filter_alt_outlined),
              label: Text(l.roastersFilterBeans),
            ),
          ]),
        ),
      ]),
    );
  }
}
