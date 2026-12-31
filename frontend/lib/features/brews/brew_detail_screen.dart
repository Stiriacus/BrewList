import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brew_math.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models/brew.dart';
import '../../data/repository.dart';
import '../../l10n/l10n.dart';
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
      appBar: AppBar(title: Text(context.l10n.brewsDetailTitle)),
      body: AsyncBody(
        value: async,
        builder: (list) {
          final brew = list.where((b) => b.id == id).firstOrNull;
          if (brew == null) return EmptyState(title: context.l10n.brewsNotFound);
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
    final l = context.l10n;
    final ok = await confirm(context,
        title: l.brewsDeleteTitle, message: l.brewsDeleteMessage(Fmt.grams(brew.doseG)));
    if (!ok) return;
    try {
      await ref.read(repositoryProvider).deleteBrew(brew);
      if (router.state.pathParameters['id'] != null) router.go('/log');
      showMessage(m, l.brewsDeleted);
    } catch (e) {
      showMessage(m, l.commonError('$e'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coffee = ref.watch(coffeeMapProvider)[brew.coffeeId];
    final recipe = brew.recipeId == null ? null : ref.watch(recipeMapProvider)[brew.recipeId];
    final stats = ref.watch(coffeeStatsProvider)[brew.coffeeId];
    final equipment = (ref.watch(equipmentProvider).value ?? const []).where((e) => brew.equipmentIds.contains(e.id)).toList();
    final t = Theme.of(context).textTheme;
    final wide = MediaQuery.sizeOf(context).width >= 560;
    final l = context.l10n;

    final tiles = [
      (l.brewsDose, Fmt.grams(brew.doseG), Icons.scale_outlined),
      (l.brewsWater, Fmt.grams(brew.waterG), Icons.water_drop_outlined),
      (l.brewsRatio, BrewMath.ratioLabel(brew.ratio), Icons.balance_outlined),
      (l.brewsTemperature, Fmt.temp(brew.waterTempC), Icons.thermostat_outlined),
      (l.brewsBrewTimeTile, brew.brewTimeSec == null ? '–' : '${Fmt.duration(brew.brewTimeSec)} min', Icons.timer_outlined),
      (l.brewsGrindSize, brew.grindLabel.isEmpty ? '–' : brew.grindLabel, Icons.tune),
      if (brew.tdsPct != null) ('TDS', '${Fmt.num_(brew.tdsPct, decimals: 2)} %', Icons.science_outlined),
      if (brew.extractionPct != null) (l.brewsExtraction, '${Fmt.num_(brew.extractionPct)} %', Icons.percent),
      if (brew.beverageG != null) (l.brewsBeverage, Fmt.grams(brew.beverageG), Icons.local_cafe_outlined),
      if (brew.pressureBar != null) (l.brewsPressure, '${Fmt.num_(brew.pressureBar)} bar', Icons.speed),
      if (brew.preinfusionSec != null) (l.brewsPreinfusion, '${brew.preinfusionSec} s', Icons.hourglass_top),
      if (brew.waterRecipe.isNotEmpty) (l.brewsWaterRecipe, brew.waterRecipe, Icons.water_outlined),
      if (brew.waterHardnessDh != null) (l.brewsWaterHardness, '${Fmt.num_(brew.waterHardnessDh)} °dH', Icons.opacity),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          MethodIcon(brew.method, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(coffee?.name ?? l.brewsDeletedCoffee, style: t.headlineSmall),
              Text(
                [Fmt.dateTime(brew.brewedAt), brew.method.label, ?recipe?.name].join(' · '),
                style: t.bodySmall,
              ),
              const SizedBox(height: 6),
              RatingStars(brew.rating, size: 22),
            ]),
          ),
          PopupMenuButton<String>(
            tooltip: l.brewsMoreActions,
            onSelected: (v) {
              if (v == 'edit') context.go('/log/${brew.id}/edit');
              if (v == 'delete') _delete(context, ref);
              if (v == 'coffee' && coffee != null) context.go('/coffees/${coffee.id}');
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'edit', child: ListTile(leading: const Icon(Icons.edit_outlined), title: Text(l.commonEdit))),
              if (coffee != null)
                PopupMenuItem(value: 'coffee', child: ListTile(leading: const Icon(Icons.coffee_outlined), title: Text(l.brewsGoToCoffee))),
              PopupMenuItem(value: 'delete', child: ListTile(leading: const Icon(Icons.delete_outline), title: Text(l.commonDelete))),
            ],
          ),
        ]),
        const SizedBox(height: 16),
        if (brew.hasSensory)
          Panel(
            color: KColors.background,
            child: Column(children: [
              Align(alignment: Alignment.centerLeft, child: SectionTitle(l.brewsFlavorWheel)),
              FlavorRadar(
                values: [brew.acidity, brew.sweetness, brew.body, brew.bitterness, brew.aroma].map((e) => e.toDouble()).toList(),
                compare: stats != null && stats.brewCount > 1
                    ? [stats.acidity, stats.sweetness, stats.body, stats.bitterness, stats.aroma]
                    : null,
                size: wide ? 280 : 240,
              ),
              if (stats != null && stats.brewCount > 1)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    _Legend(color: KColors.copper, label: l.brewsLegendThisBrew),
                    const SizedBox(width: 16),
                    _Legend(color: KColors.copperLight, label: l.brewsLegendCoffeeAverage),
                  ]),
                ),
            ]),
          )
        else
          Panel(
            color: KColors.background,
            child: Text(l.brewsNoSensory, style: TextStyle(color: KColors.muted)),
          ),
        const SizedBox(height: 16),
        SectionTitle(l.brewsParameters),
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
        if (equipment.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(spacing: 6, runSpacing: 6, children: [for (final e in equipment) Tag(e.name)]),
        ],
        const SizedBox(height: 16),
        SectionTitle(l.brewsNotes),
        Panel(
          color: KColors.field,
          child: Text(
            brew.notes.isEmpty ? l.brewsNoNotes : brew.notes,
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
              label: Text(l.brewsRepeatRecipe),
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: l.brewsLogWithParams,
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
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: KRadius.controlBr)),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 12, color: KColors.muted)),
      ]);
}
