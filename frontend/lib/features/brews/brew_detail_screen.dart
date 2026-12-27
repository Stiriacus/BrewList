import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brew_math.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models/brew.dart';
import '../../data/repository.dart';
import '../../shared/widgets.dart';
import '../coffees/coffee_providers.dart';
import '../timer/brew_assistant_screen.dart';
import 'flavor_radar.dart';

class BrewDetailScreen extends ConsumerWidget {
  const BrewDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(brewsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Brühung')),
      body: AsyncBody(
        value: async,
        builder: (list) {
          final brew = list.where((b) => b.id == id).firstOrNull;
          if (brew == null) return const EmptyState(title: 'Brühung nicht gefunden');
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: BrewDetailPanel(brew: brew)),
          );
        },
      ),
    );
  }
}

class BrewDetailPanel extends ConsumerWidget {
  const BrewDetailPanel({super.key, required this.brew});
  final Brew brew;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final m = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final ok = await confirm(context,
        title: 'Brühung löschen?', message: 'Die Dosis von ${Fmt.grams(brew.doseG)} wird dem Bestand wieder gutgeschrieben.');
    if (!ok) return;
    try {
      await ref.read(repositoryProvider).deleteBrew(brew);
      if (router.state.pathParameters['id'] != null) router.go('/log');
      showMessage(m, 'Brühung gelöscht');
    } catch (e) {
      showMessage(m, 'Fehler: $e');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coffee = ref.watch(coffeeMapProvider)[brew.coffeeId];
    final recipe = brew.recipeId == null ? null : ref.watch(recipeMapProvider)[brew.recipeId];
    final stats = ref.watch(coffeeStatsProvider)[brew.coffeeId];
    final t = Theme.of(context).textTheme;
    final wide = MediaQuery.sizeOf(context).width >= 560;

    final tiles = [
      ('Dosis', Fmt.grams(brew.doseG), Icons.scale_outlined),
      ('Wasser', Fmt.grams(brew.waterG), Icons.water_drop_outlined),
      ('Ratio', BrewMath.ratioLabel(brew.ratio), Icons.balance_outlined),
      ('Temperatur', Fmt.temp(brew.waterTempC), Icons.thermostat_outlined),
      ('Durchlaufzeit', brew.brewTimeSec == null ? '–' : '${Fmt.duration(brew.brewTimeSec)} min', Icons.timer_outlined),
      ('Mahlgrad', brew.grindLabel.isEmpty ? '–' : brew.grindLabel, Icons.tune),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          MethodIcon(brew.method, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(coffee?.name ?? 'Gelöschte Sorte', style: t.headlineSmall),
              Text(
                [Fmt.dateTime(brew.brewedAt), brew.method.label, ?recipe?.name].join(' · '),
                style: t.bodySmall,
              ),
              const SizedBox(height: 6),
              RatingStars(brew.rating, size: 22),
            ]),
          ),
          PopupMenuButton<String>(
            tooltip: 'Weitere Aktionen',
            onSelected: (v) {
              if (v == 'edit') context.go('/log/${brew.id}/edit');
              if (v == 'delete') _delete(context, ref);
              if (v == 'coffee' && coffee != null) context.go('/coffees/${coffee.id}');
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Bearbeiten'))),
              if (coffee != null)
                const PopupMenuItem(value: 'coffee', child: ListTile(leading: Icon(Icons.coffee_outlined), title: Text('Zur Sorte'))),
              const PopupMenuItem(value: 'delete', child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Löschen'))),
            ],
          ),
        ]),
        const SizedBox(height: 16),
        if (brew.hasSensory)
          Panel(
            color: KColors.background,
            child: Column(children: [
              const Align(alignment: Alignment.centerLeft, child: SectionTitle('Geschmacksrad')),
              FlavorRadar(
                values: [brew.acidity, brew.sweetness, brew.body, brew.bitterness, brew.aroma].map((e) => e.toDouble()).toList(),
                compare: stats != null && stats.brewCount > 1
                    ? [stats.acidity, stats.sweetness, stats.body, stats.bitterness, stats.aroma]
                    : null,
                size: wide ? 280 : 240,
              ),
              if (stats != null && stats.brewCount > 1)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    _Legend(color: KColors.copper, label: 'Diese Brühung'),
                    SizedBox(width: 16),
                    _Legend(color: KColors.copperLight, label: 'Ø dieser Sorte'),
                  ]),
                ),
            ]),
          )
        else
          const Panel(
            color: KColors.background,
            child: Text('Keine Sensorik-Werte erfasst. Über „Bearbeiten“ ergänzen.', style: TextStyle(color: KColors.muted)),
          ),
        const SizedBox(height: 16),
        const SectionTitle('Parameter'),
        GridView.count(
          crossAxisCount: wide ? 3 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: wide ? 1.9 : 1.7,
          children: [
            for (final (label, value, icon) in tiles)
              ValueTile(label: label, value: value, icon: Icon(icon, size: 16, color: KColors.muted)),
          ],
        ),
        const SizedBox(height: 16),
        const SectionTitle('Notizen'),
        Panel(
          color: Colors.white,
          child: Text(
            brew.notes.isEmpty ? 'Keine Notizen.' : brew.notes,
            style: TextStyle(color: brew.notes.isEmpty ? KColors.muted : KColors.text, height: 1.4),
          ),
        ),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: () => context.go(AssistantSetup.toLocation(
                recipeId: brew.recipeId,
                coffeeId: brew.coffeeId,
                method: brew.method,
                doseG: brew.doseG,
                ratio: double.parse(brew.ratio.toStringAsFixed(2)),
                tempC: brew.waterTempC,
                grinder: brew.grinder,
                grindSetting: brew.grindSetting,
              )),
              icon: const Icon(Icons.replay),
              label: const Text('Dieses Rezept wiederholen'),
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: 'Direkt mit diesen Parametern loggen',
            child: OutlinedButton(
              onPressed: () => context.go('/log/new', extra: BrewDraft.fromBrew(brew)),
              child: const Icon(Icons.edit_note),
            ),
          ),
        ]),
      ]),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, color: KColors.muted)),
      ]);
}
