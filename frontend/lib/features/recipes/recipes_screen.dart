import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brew_math.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models/enums.dart';
import '../../data/models/recipe.dart';
import '../../data/repository.dart';
import '../../data/settings_store.dart';
import '../../l10n/l10n.dart';
import '../../shared/responsive_scaffold.dart';
import '../../shared/widgets.dart';
import '../timer/brew_assistant_screen.dart';
import 'recipe_editor.dart';
import 'recipe_import_dialog.dart';
import 'recipe_share_dialog.dart';

class RecipesScreen extends ConsumerStatefulWidget {
  const RecipesScreen({super.key, this.importPayload});

  /// Rezept aus einem Teilen-Link; öffnet den Import mit Vorschau.
  final String? importPayload;

  @override
  ConsumerState<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends ConsumerState<RecipesScreen> {
  late double _dose = ref.read(settingsProvider).defaultDoseG.clamp(10, 60);
  late double _ratio = ref.read(settingsProvider).defaultRatio.clamp(10, 20);
  bool _espresso = false;
  String? _recipeId;

  @override
  void initState() {
    super.initState();
    _openShared();
  }

  @override
  void didUpdateWidget(RecipesScreen old) {
    super.didUpdateWidget(old);
    if (widget.importPayload != old.importPayload) _openShared();
  }

  void _openShared() {
    final payload = widget.importPayload;
    if (payload == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _import(payload);
      // Sonst öffnet ein Neuladen denselben Import noch einmal.
      if (mounted) context.go('/recipes');
    });
  }

  Future<void> _import([String? payload]) =>
      showDialog<void>(context: context, builder: (_) => RecipeImportDialog(payload: payload));

  void _setEspresso(bool v) => setState(() {
        _espresso = v;
        _ratio = v ? 2.0 : 16.0;
        _dose = v ? 18 : 15;
      });

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(recipesProvider);
    final l = context.l10n;
    return Scaffold(
      body: PageBody(
        scroll: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          PageHeader(
            title: l.recipesTitle,
            trailingIcon: Icon(Icons.calculate, color: KColors.copper, size: 22),
            actions: [
              IconButton(onPressed: _import, tooltip: l.importTitle, icon: const Icon(Icons.file_download_outlined)),
              const SizedBox(width: 6),
              FilledButton.icon(
                onPressed: () => showAdaptiveModal<void>(context, builder: (_) => const RecipeEditor()),
                icon: const Icon(Icons.add),
                label: Text(isWide(context) ? l.recipesNewCustom : l.recipesNewShort),
              ),
            ],
          ),
          _calculator(async.value ?? const []),
          const SizedBox(height: 24),
          SectionTitle(l.recipesLibrary),
          AsyncBody(value: async, builder: _library),
        ]),
      ),
    );
  }

  Widget _calculator(List<Recipe> recipes) {
    final water = BrewMath.water(_dose, _ratio);
    final bloom = BrewMath.bloom(_dose, totalWaterG: water);
    final candidates = recipes.where((r) => _espresso ? r.method.isEspresso : !r.method.isEspresso).toList();
    final selected = candidates.firstWhereOrNull((r) => r.id == _recipeId);
    final wide = isWide(context);
    final l = context.l10n;

    final sliders = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: SectionTitle(l.recipesCalculator)),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: false, label: Text(l.recipesFilter)),
            ButtonSegment(value: true, label: Text(l.recipesEspresso)),
          ],
          selected: {_espresso},
          onSelectionChanged: (s) => _setEspresso(s.first),
        ),
      ]),
      const SizedBox(height: 8),
      _LabeledSlider(
        label: l.recipesCoffeeAmount,
        value: '${Fmt.num_(_dose)} g',
        slider: Slider(
          value: _dose,
          min: _espresso ? 7 : 10,
          max: _espresso ? 25 : 60,
          divisions: _espresso ? 36 : 100,
          label: '${Fmt.num_(_dose)} g',
          onChanged: (v) => setState(() => _dose = (v * 2).round() / 2),
        ),
      ),
      _LabeledSlider(
        label: l.recipesBrewRatio,
        value: BrewMath.ratioLabel(_ratio),
        slider: Slider(
          value: _ratio,
          min: _espresso ? 1.5 : 10,
          max: _espresso ? 3 : 20,
          divisions: _espresso ? 15 : 20,
          label: BrewMath.ratioLabel(_ratio),
          onChanged: (v) => setState(() => _ratio = _espresso ? (v * 10).round() / 10 : (v * 2).round() / 2),
        ),
      ),
    ]);

    final results = Row(children: [
      Expanded(child: _ResultCard(label: _espresso ? l.recipesYield : l.recipesWater, value: Fmt.num_(water, decimals: 1), unit: 'g')),
      const SizedBox(width: 10),
      Expanded(child: _ResultCard(label: l.recipesCoffee, value: Fmt.num_(_dose), unit: 'g')),
      const SizedBox(width: 10),
      Expanded(
        child: _ResultCard(
          label: l.recipesBloomWater,
          value: _espresso ? '–' : Fmt.num_(bloom, decimals: 0),
          unit: _espresso ? '' : 'g',
          hint: _espresso ? null : l.recipesBloomHint,
        ),
      ),
    ]);

    final brew = Row(children: [
      Expanded(
        child: DropdownButtonFormField<String?>(
          borderRadius: KRadius.surfaceBr,
          initialValue: selected?.id,
          isExpanded: true,
          decoration: InputDecoration(labelText: l.recipesScaleRecipe),
          items: [
            DropdownMenuItem(value: null, child: Text(l.recipesFreeMode)),
            for (final r in candidates) DropdownMenuItem(value: r.id, child: Text(r.name, overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (v) => setState(() => _recipeId = v),
        ),
      ),
      const SizedBox(width: 10),
      FilledButton.icon(
        onPressed: () => context.go(AssistantSetup.toLocation(
          recipeId: selected?.id,
          method: selected == null && _espresso ? BrewMethod.espresso : null,
          doseG: _dose,
          ratio: _ratio,
          tempC: selected?.waterTempC,
        )),
        icon: const Icon(Icons.play_arrow),
        label: Text(wide ? l.recipesBrewWithValues : l.recipesBrew),
      ),
    ]);

    final preview = selected == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Wrap(spacing: 6, runSpacing: 6, children: [
              for (final p in BrewMath.scaleRecipe(selected, doseG: _dose, ratio: _ratio).phases)
                Tag('${p.title}: ${p.waterAddG > 0 ? '+${Fmt.num_(p.waterAddG)} g' : '${p.durationSec} s'}'),
            ]),
          );

    return Panel(
      padding: const EdgeInsets.all(20),
      child: MediaQuery.sizeOf(context).width >= 1100
          ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: sliders),
              const SizedBox(width: 28),
              Expanded(child: Column(children: [const SizedBox(height: 52), results, const SizedBox(height: 16), brew, ?preview])),
            ])
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              sliders,
              const SizedBox(height: 12),
              results,
              const SizedBox(height: 16),
              brew,
              ?preview,
            ]),
    );
  }

  Widget _library(List<Recipe> recipes) {
    if (recipes.isEmpty) {
      return EmptyState(
        title: context.l10n.recipesEmptyTitle,
        message: context.l10n.recipesEmptyMessage,
      );
    }
    return LayoutBuilder(builder: (context, c) {
      final cols = (c.maxWidth / 300).floor().clamp(1, 4);
      final w = (c.maxWidth - (cols - 1) * 12) / cols;
      return Wrap(spacing: 12, runSpacing: 12, children: [
        for (final r in recipes) SizedBox(width: w, child: RecipeCard(recipe: r)),
      ]);
    });
  }
}

class _LabeledSlider extends StatelessWidget {
  const _LabeledSlider({required this.label, required this.value, required this.slider});
  final String label;
  final String value;
  final Widget slider;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            const Spacer(),
            Text(value, style: TextStyle(fontWeight: FontWeight.w700, color: KColors.copper, fontSize: 16, fontFeatures: tabular)),
          ]),
          slider,
        ]),
      );
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.label, required this.value, required this.unit, this.hint});
  final String label;
  final String value;
  final String unit;
  final String? hint;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(color: KColors.sand, borderRadius: KRadius.surfaceBr),
        child: Column(children: [
          Text(label, style: TextStyle(fontSize: 13, color: KColors.muted)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: value, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
                TextSpan(text: unit.isEmpty ? '' : ' $unit', style: TextStyle(fontSize: 16, color: KColors.muted)),
              ]),
              style: const TextStyle(fontFeatures: tabular),
            ),
          ),
          Text(hint ?? ' ', style: TextStyle(fontSize: 11.5, color: KColors.muted)),
        ]),
      );
}

class RecipeCard extends ConsumerWidget {
  const RecipeCard({super.key, required this.recipe});
  final Recipe recipe;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final m = ScaffoldMessenger.of(context);
    final l = context.l10n;
    if (!await confirm(context, title: l.recipesDeleteConfirm(recipe.name))) return;
    try {
      await ref.read(repositoryProvider).deleteRecipe(recipe);
      showMessage(m, l.recipesDeleted);
    } catch (e) {
      showMessage(m, l.commonError('$e'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final l = context.l10n;
    return Panel(
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(top: 4), child: MethodIcon(recipe.method, size: 30)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(recipe.name, style: t.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Wrap(spacing: 6, runSpacing: 4, children: [
                Tag(recipe.author.isEmpty ? l.recipesAuthorOwn : recipe.author, filled: true),
                Tag(recipe.method.label),
                if (recipe.isPreset) Tag(l.recipesPreset),
              ]),
            ]),
          ),
          PopupMenuButton<String>(
            tooltip: l.recipesActions,
            onSelected: (v) {
              if (v == 'edit') showAdaptiveModal<void>(context, builder: (_) => RecipeEditor(initial: recipe));
              if (v == 'copy') {
                showAdaptiveModal<void>(context, builder: (_) => RecipeEditor(initial: recipe, duplicate: true));
              }
              if (v == 'share') showDialog<void>(context: context, builder: (_) => RecipeShareDialog(recipe: recipe));
              if (v == 'delete') _delete(context, ref);
            },
            itemBuilder: (_) => [
              if (!recipe.isPreset)
                PopupMenuItem(value: 'edit', child: ListTile(leading: const Icon(Icons.edit_outlined), title: Text(l.commonEdit))),
              PopupMenuItem(value: 'copy', child: ListTile(leading: const Icon(Icons.copy_outlined), title: Text(l.recipesDuplicate))),
              PopupMenuItem(value: 'share', child: ListTile(leading: const Icon(Icons.share_outlined), title: Text(l.shareAction))),
              PopupMenuItem(value: 'delete', child: ListTile(leading: const Icon(Icons.delete_outline), title: Text(l.commonDelete))),
            ],
          ),
        ]),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Text(
            '${Fmt.num_(recipe.defaultDoseG)} g · ${BrewMath.ratioLabel(recipe.defaultRatio)} · ${Fmt.temp(recipe.waterTempC)} · '
            '${Fmt.duration(recipe.totalDurationSec)} min · ${l.recipesPhaseCount(recipe.phases.length)}',
            style: t.bodySmall?.copyWith(fontFeatures: tabular),
          ),
        ),
        if (recipe.description.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6, right: 8),
            child: Text(recipe.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: t.bodyMedium),
          ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: OutlinedButton.icon(
            onPressed: () => context.go(AssistantSetup.toLocation(recipeId: recipe.id)),
            icon: const Icon(Icons.play_arrow),
            label: Text(l.recipesBrew),
          ),
        ),
      ]),
    );
  }
}
