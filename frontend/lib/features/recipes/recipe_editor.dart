import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brew_math.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models/enums.dart';
import '../../data/models/recipe.dart';
import '../../data/repository.dart';
import '../../l10n/l10n.dart';
import '../../shared/form_fields.dart';
import '../../shared/widgets.dart';

/// Rezept-Editor mit beliebig vielen Timer-Phasen.
class RecipeEditor extends ConsumerStatefulWidget {
  const RecipeEditor({super.key, this.initial, this.duplicate = false});
  final Recipe? initial;
  final bool duplicate;

  @override
  ConsumerState<RecipeEditor> createState() => _RecipeEditorState();
}

class _PhaseCtl {
  _PhaseCtl(RecipePhase p)
      : title = TextEditingController(text: p.title),
        water = TextEditingController(text: Fmt.num_(p.waterAddG)),
        duration = TextEditingController(text: '${p.durationSec}'),
        instruction = TextEditingController(text: p.instruction);

  final TextEditingController title;
  final TextEditingController water;
  final TextEditingController duration;
  final TextEditingController instruction;
  final key = UniqueKey();

  RecipePhase toPhase(int step) => RecipePhase(
        step: step,
        title: title.text.trim().isEmpty ? l10n.recipesDefaultPhaseTitle('$step') : title.text.trim(),
        waterAddG: Fmt.parse(water.text) ?? 0,
        durationSec: (Fmt.parse(duration.text) ?? 0).round(),
        instruction: instruction.text.trim(),
      );

  void dispose() {
    title.dispose();
    water.dispose();
    duration.dispose();
    instruction.dispose();
  }
}

class _RecipeEditorState extends ConsumerState<RecipeEditor> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(
      text: widget.initial == null ? '' : (widget.duplicate ? l10n.recipesCopyName(widget.initial!.name) : widget.initial!.name));
  late final _author = TextEditingController(text: widget.duplicate ? l10n.recipesAuthorOwn : (widget.initial?.author ?? l10n.recipesAuthorOwn));
  late final _dose = TextEditingController(text: Fmt.num_(widget.initial?.defaultDoseG ?? 15));
  late final _ratio = TextEditingController(text: Fmt.num_(widget.initial?.defaultRatio ?? 16));
  late final _temp = TextEditingController(text: Fmt.num_(widget.initial?.waterTempC ?? 93));
  late final _desc = TextEditingController(text: widget.initial?.description);
  late BrewMethod _method = widget.initial?.method ?? BrewMethod.v60;
  late final List<_PhaseCtl> _phases = [
    for (final p in widget.initial?.phases ??
        [
          RecipePhase(step: 1, title: l10n.recipesDefaultBloomTitle, waterAddG: 45, durationSec: 45, instruction: l10n.recipesDefaultBloomHint),
          RecipePhase(step: 2, title: l10n.recipesDefaultPourTitle, waterAddG: 195, durationSec: 60, instruction: l10n.recipesDefaultPourHint),
          RecipePhase(step: 3, title: l10n.recipesDefaultDrawdownTitle, waterAddG: 0, durationSec: 60, instruction: l10n.recipesDefaultDrawdownHint),
        ])
      _PhaseCtl(p),
  ];
  bool _saving = false;

  bool get _editing => widget.initial != null && !widget.duplicate && widget.initial!.id.isNotEmpty;

  @override
  void dispose() {
    for (final c in [_name, _author, _dose, _ratio, _temp, _desc]) {
      c.dispose();
    }
    for (final p in _phases) {
      p.dispose();
    }
    super.dispose();
  }

  List<RecipePhase> get _currentPhases => [for (var i = 0; i < _phases.length; i++) _phases[i].toPhase(i + 1)];

  double get _target => BrewMath.water(Fmt.parse(_dose.text) ?? 0, Fmt.parse(_ratio.text) ?? 0);

  void _scaleToTarget() {
    final scaled = BrewMath.scalePhases(_currentPhases, _target, decimals: (Fmt.parse(_ratio.text) ?? 16) < 4 ? 1 : 0);
    setState(() {
      for (var i = 0; i < _phases.length; i++) {
        _phases[i].water.text = Fmt.num_(scaled[i].waterAddG);
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final m = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final l = context.l10n;
    final base = _editing ? widget.initial! : const Recipe(name: '');
    final r = Recipe(
      id: _editing ? base.id : '',
      name: _name.text.trim(),
      author: _author.text.trim(),
      method: _method,
      defaultDoseG: Fmt.parse(_dose.text) ?? 15,
      defaultRatio: Fmt.parse(_ratio.text) ?? 16,
      waterTempC: Fmt.parse(_temp.text) ?? 93,
      description: _desc.text.trim(),
      phases: _currentPhases,
    );
    setState(() => _saving = true);
    try {
      await ref.read(repositoryProvider).saveRecipe(r);
      nav.pop();
      showMessage(m, l.recipesSaved(r.name));
    } catch (e) {
      setState(() => _saving = false);
      showMessage(m, l.commonSaveFailed('$e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final phases = _currentPhases;
    final total = phases.fold<double>(0, (s, p) => s + p.waterAddG);
    final duration = phases.fold<int>(0, (s, p) => s + p.durationSec);
    final mismatch = (total - _target).abs() > 0.5;
    final wide = MediaQuery.sizeOf(context).width >= 560;
    final l = context.l10n;

    return Scaffold(
      backgroundColor: KColors.background,
      appBar: AppBar(
        backgroundColor: KColors.surface,
        leading: IconButton(tooltip: l.commonClose, icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
        title: Text(_editing ? l.recipesEditTitle : l.recipesNewTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(onPressed: _saving ? null : _save, child: Text(l.commonSave)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.all(20), children: [
          FormSection(l.recipesSectionGeneral),
          TextFormField(
            controller: _name,
            decoration: InputDecoration(labelText: l.recipesNameLabel),
            validator: (v) => (v == null || v.trim().isEmpty) ? l.recipesNameRequired : null,
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextFormField(controller: _author, decoration: InputDecoration(labelText: l.recipesAuthor))),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<BrewMethod>(
                borderRadius: KRadius.surfaceBr,
                initialValue: _method,
                decoration: InputDecoration(labelText: l.recipesMethod),
                items: [for (final m in BrewMethod.values) DropdownMenuItem(value: m, child: Text(m.label))],
                onChanged: (m) => setState(() => _method = m!),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: NumberField(controller: _dose, label: l.recipesDose, suffix: 'g', required: true, onChanged: (_) => setState(() {}))),
            const SizedBox(width: 12),
            Expanded(child: NumberField(controller: _ratio, label: l.recipesRatioLabel, required: true, onChanged: (_) => setState(() {}))),
            const SizedBox(width: 12),
            Expanded(child: NumberField(controller: _temp, label: l.recipesTemp, suffix: '°C', max: 100)),
          ]),
          const SizedBox(height: 12),
          TextFormField(controller: _desc, maxLines: 2, decoration: InputDecoration(labelText: l.recipesDescription)),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: FormSection(l.recipesPhases)),
            Text(
              '${Fmt.num_(total)} g / ${Fmt.num_(_target)} g · ${Fmt.duration(duration)} min',
              style: TextStyle(
                fontFeatures: tabular,
                fontWeight: FontWeight.w600,
                color: mismatch ? KColors.negative : KColors.muted,
              ),
            ),
          ]),
          if (mismatch)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _scaleToTarget,
                icon: const Icon(Icons.auto_fix_high),
                label: Text(l.recipesScaleWater(Fmt.num_(_target))),
              ),
            ),
          for (var i = 0; i < _phases.length; i++)
            Padding(
              key: _phases[i].key,
              padding: const EdgeInsets.only(bottom: 10),
              child: Panel(
                padding: const EdgeInsets.fromLTRB(12, 10, 4, 12),
                child: Column(children: [
                  Row(children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: KColors.text,
                      child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _phases[i].title,
                        decoration: InputDecoration(labelText: l.recipesPhaseTitle, isDense: true),
                      ),
                    ),
                    IconButton(
                      tooltip: l.recipesMoveUp,
                      onPressed: i == 0 ? null : () => setState(() => _phases.insert(i - 1, _phases.removeAt(i))),
                      icon: const Icon(Icons.arrow_upward),
                    ),
                    IconButton(
                      tooltip: l.recipesMoveDown,
                      onPressed: i == _phases.length - 1 ? null : () => setState(() => _phases.insert(i + 1, _phases.removeAt(i))),
                      icon: const Icon(Icons.arrow_downward),
                    ),
                    IconButton(
                      tooltip: l.recipesRemovePhase,
                      onPressed: _phases.length <= 1 ? null : () => setState(() => _phases.removeAt(i).dispose()),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Flex(
                      direction: wide ? Axis.horizontal : Axis.vertical,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: wide ? 120 : double.infinity,
                          child: NumberField(controller: _phases[i].water, label: l.recipesWaterAdd, suffix: 'g', onChanged: (_) => setState(() {})),
                        ),
                        SizedBox(width: wide ? 10 : 0, height: wide ? 0 : 10),
                        SizedBox(
                          width: wide ? 110 : double.infinity,
                          child: NumberField(controller: _phases[i].duration, label: l.recipesDuration, suffix: 's', required: true, onChanged: (_) => setState(() {})),
                        ),
                        SizedBox(width: wide ? 10 : 0, height: wide ? 0 : 10),
                        if (wide)
                          Expanded(child: TextFormField(controller: _phases[i].instruction, decoration: InputDecoration(labelText: l.recipesPourHint)))
                        else
                          TextFormField(controller: _phases[i].instruction, decoration: InputDecoration(labelText: l.recipesPourHint)),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          OutlinedButton.icon(
            onPressed: () => setState(() => _phases.add(_PhaseCtl(RecipePhase(step: _phases.length + 1, title: l.recipesDefaultPourTitle, durationSec: 30)))),
            icon: const Icon(Icons.add),
            label: Text(l.recipesAddPhase),
          ),
          const SizedBox(height: 40),
        ]),
      ),
    );
  }
}
