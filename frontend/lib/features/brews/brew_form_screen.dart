import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brew_math.dart';
import '../../core/constants.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models/bag.dart';
import '../../data/models/brew.dart';
import '../../data/models/coffee.dart';
import '../../data/models/enums.dart';
import '../../data/models/equipment.dart';
import '../../data/repository.dart';
import '../../data/settings_store.dart';
import '../../l10n/l10n.dart';
import '../../shared/form_fields.dart';
import '../../shared/widgets.dart';

/// Schnell-Log-Formular (Anlegen und Bearbeiten).
class BrewFormScreen extends ConsumerStatefulWidget {
  const BrewFormScreen({super.key, this.draft, this.coffeeId, this.editId});
  final BrewDraft? draft;
  final String? coffeeId;
  final String? editId;

  @override
  ConsumerState<BrewFormScreen> createState() => _BrewFormScreenState();
}

class _BrewFormScreenState extends ConsumerState<BrewFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dose = TextEditingController();
  final _water = TextEditingController();
  final _temp = TextEditingController();
  final _grinder = TextEditingController();
  final _grind = TextEditingController();
  final _time = TextEditingController();
  final _notes = TextEditingController();
  final _tds = TextEditingController();
  final _beverage = TextEditingController();
  final _waterRecipe = TextEditingController();
  final _hardness = TextEditingController();
  final _pressure = TextEditingController();
  final _preinfusion = TextEditingController();

  Brew? _original;
  bool _ready = false;
  bool _saving = false;
  String? _coffeeId;
  String? _bagId; // null = der Server wählt die nächste Packung
  String? _recipeId;
  BrewMethod _method = BrewMethod.v60;
  Set<String> _equipment = {};
  DateTime _brewedAt = DateTime.now();
  double _rating = 0;
  final _sensory = <String, int>{'acidity': 0, 'sweetness': 0, 'body': 0, 'bitterness': 0, 'aroma': 0};

  @override
  void dispose() {
    for (final c in [_dose, _water, _temp, _grinder, _grind, _time, _notes, _tds, _beverage, _waterRecipe, _hardness, _pressure, _preinfusion]) {
      c.dispose();
    }
    super.dispose();
  }

  void _init(List<Brew> brews) {
    if (_ready) return;
    _ready = true;
    final s = ref.read(settingsProvider);
    if (widget.editId != null) {
      final b = brews.firstWhereOrNull((e) => e.id == widget.editId);
      if (b != null) {
        _original = b;
        _coffeeId = b.coffeeId;
        _bagId = b.bagId;
        _brewedAt = b.brewedAt;
        _rating = b.rating;
        _notes.text = b.notes;
        if (b.tdsPct != null) _tds.text = Fmt.num_(b.tdsPct, decimals: 2);
        if (b.beverageG != null) _beverage.text = Fmt.num_(b.beverageG);
        _sensory
          ..['acidity'] = b.acidity
          ..['sweetness'] = b.sweetness
          ..['body'] = b.body
          ..['bitterness'] = b.bitterness
          ..['aroma'] = b.aroma;
        _applyDraft(BrewDraft.fromBrew(b));
        return;
      }
    }
    // Neue Brühung: Geräte der letzten Brühung mit dieser Methode vorschlagen.
    final method = widget.draft?.method ?? s.defaultMethod;
    _equipment = {...?brews.firstWhereOrNull((b) => b.method == method)?.equipmentIds};
    // Das Wasser wechselt selten: von der letzten Brühung übernehmen.
    final last = brews.firstOrNull;
    _waterRecipe.text = last?.waterRecipe ?? '';
    if (last?.waterHardnessDh != null) _hardness.text = Fmt.num_(last!.waterHardnessDh);
    final d = widget.draft;
    _coffeeId = d?.coffeeId ?? widget.coffeeId;
    _applyDraft(BrewDraft(
      recipeId: d?.recipeId,
      method: d?.method ?? s.defaultMethod,
      doseG: d?.doseG ?? s.defaultDoseG,
      waterG: d?.waterG ?? BrewMath.water(d?.doseG ?? s.defaultDoseG, s.defaultRatio),
      waterTempC: d?.waterTempC ?? s.defaultTempC,
      grinder: d?.grinder ?? s.defaultGrinder,
      grindSetting: d?.grindSetting,
      brewTimeSec: d?.brewTimeSec,
    ));
  }

  void _applyDraft(BrewDraft d) {
    _recipeId = d.recipeId ?? _recipeId;
    _method = d.method ?? _method;
    if (d.doseG != null) _dose.text = Fmt.num_(d.doseG, decimals: 1);
    if (d.waterG != null) _water.text = Fmt.num_(d.waterG, decimals: 1);
    if (d.waterTempC != null) _temp.text = Fmt.num_(d.waterTempC, decimals: 1);
    if (d.grinder != null) _grinder.text = d.grinder!;
    if (d.grindSetting != null) _grind.text = d.grindSetting!;
    if (d.equipmentIds != null) _equipment = {...d.equipmentIds!};
    if (d.waterRecipe != null) _waterRecipe.text = d.waterRecipe!;
    if (d.waterHardnessDh != null) _hardness.text = Fmt.num_(d.waterHardnessDh);
    if (d.pressureBar != null) _pressure.text = Fmt.num_(d.pressureBar);
    if (d.preinfusionSec != null) _preinfusion.text = '${d.preinfusionSec}';
    if (d.brewTimeSec != null) _time.text = Fmt.duration(d.brewTimeSec);
  }

  Future<void> _takeLast() async {
    final m = ScaffoldMessenger.of(context);
    final l = context.l10n;
    if (_coffeeId == null) return;
    final Brew? last;
    try {
      last = await ref.read(repositoryProvider).lastBrewFor(_coffeeId!);
    } catch (e) {
      showMessage(m, l.commonError('$e'));
      return;
    }
    if (!mounted) return;
    final found = last;
    if (found == null) {
      showMessage(m, l.brewsNoBrewForCoffee);
      return;
    }
    setState(() => _applyDraft(BrewDraft.fromBrew(found)));
    showMessage(m, l.brewsParamsApplied(Fmt.dateTime(found.brewedAt)));
  }

  static int? _parseTime(String s) {
    final t = s.trim();
    if (t.isEmpty) return null;
    if (t.contains(':')) {
      final p = t.split(':');
      final m = int.tryParse(p[0]) ?? 0;
      final sec = int.tryParse(p.length > 1 ? p[1] : '0') ?? 0;
      return m * 60 + sec;
    }
    return int.tryParse(t);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final m = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final l = context.l10n;
    final repo = ref.read(repositoryProvider);
    final brew = Brew(
      id: _original?.id ?? '',
      coffeeId: _coffeeId!,
      bagId: _bagId,
      recipeId: _recipeId,
      brewedAt: _brewedAt,
      method: _method,
      doseG: Fmt.parse(_dose.text) ?? 0,
      waterG: Fmt.parse(_water.text) ?? 0,
      waterTempC: Fmt.parse(_temp.text),
      grinder: _grinder.text.trim(),
      grindSetting: _grind.text.trim(),
      brewTimeSec: _parseTime(_time.text),
      rating: _rating,
      acidity: _sensory['acidity']!,
      sweetness: _sensory['sweetness']!,
      body: _sensory['body']!,
      bitterness: _sensory['bitterness']!,
      aroma: _sensory['aroma']!,
      notes: _notes.text.trim(),
      equipmentIds: _equipment.toList(),
      tdsPct: Fmt.parse(_tds.text),
      beverageG: Fmt.parse(_beverage.text),
      waterRecipe: _waterRecipe.text.trim(),
      waterHardnessDh: Fmt.parse(_hardness.text),
      pressureBar: _method.isEspresso ? Fmt.parse(_pressure.text) : null,
      preinfusionSec: _method.isEspresso ? Fmt.parse(_preinfusion.text)?.round() : null,
    );
    final coffeeName = ref.read(coffeeMapProvider)[_coffeeId]?.name ?? '';
    setState(() => _saving = true);
    try {
      final res = await repo.saveBrew(brew);
      router.go('/log/${res.brew.id}');
      final depleted = res.depleted;
      if (depleted != null) {
        showMessage(
          m,
          l.brewsDepleted(coffeeName),
          action: SnackBarAction(label: l.brewsMoveToArchive, onPressed: () => repo.setBagStatus(depleted, CoffeeStatus.empty)),
        );
      } else {
        showMessage(m, _original == null ? l.brewsSavedDeducted(Fmt.grams(brew.doseG)) : l.brewsChangesSaved);
      }
    } catch (e) {
      setState(() => _saving = false);
      showMessage(m, l.commonSaveFailed('$e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final brewsAsync = ref.watch(brewsProvider);
    final coffees = ref.watch(coffeesProvider).value ?? const <Coffee>[];
    final recipes = ref.watch(recipesProvider).value ?? const [];
    final equipment = ref.watch(equipmentProvider).value ?? const <Equipment>[];
    final l = context.l10n;
    final sensoryLabels = {
      'acidity': l.brewsAcidity,
      'sweetness': l.brewsSweetness,
      'body': l.brewsBody,
      'bitterness': l.brewsBitterness,
      'aroma': l.brewsAroma,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editId == null ? l.brewsLogBrew : l.brewsEditTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.check),
              label: Text(_saving ? l.commonSaving : l.commonSave),
            ),
          ),
        ],
      ),
      body: AsyncBody(
        value: brewsAsync,
        builder: (brews) {
          _init(brews);
          final selectable = coffees.where((c) => c.status != CoffeeStatus.empty || c.id == _coffeeId).toList();
          final dose = Fmt.parse(_dose.text) ?? 0;
          final water = Fmt.parse(_water.text) ?? 0;
          final selected = coffees.firstWhereOrNull((c) => c.id == _coffeeId);
          final bag = selected?.bagById(_bagId) ?? selected?.bag;
          final available = bag == null
              ? null
              : bag.remainingG + (_original != null && _original!.bagId == bag.id ? _original!.stockDeductedG ?? 0 : 0);
          final bagChoices = selected == null
              ? const <Bag>[]
              : selected.bags.where((b) => b.status != CoffeeStatus.empty || b.id == _bagId).toList();
          final extraction = BrewMath.extraction(
            tdsPct: Fmt.parse(_tds.text),
            doseG: dose,
            waterG: water,
            beverageG: Fmt.parse(_beverage.text),
            espresso: _method.isEspresso,
          );
          final overdraw = available != null && dose > available + 0.05;
          final wide = MediaQuery.sizeOf(context).width >= 600;
          Widget pair(Widget a, Widget b) => wide
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: a), const SizedBox(width: 12), Expanded(child: b)])
              : Column(children: [a, const SizedBox(height: 12), b]);

          return Form(
            key: _formKey,
            child: ListView(padding: const EdgeInsets.all(20), children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    FormSection(l.brewsSectionCoffeeRecipe),
                    DropdownButtonFormField<String>(
                      borderRadius: KRadius.surfaceBr,
                      initialValue: selectable.any((c) => c.id == _coffeeId) ? _coffeeId : null,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l.brewsCoffeeRequired, prefixIcon: const Icon(Icons.coffee_outlined)),
                      items: [
                        for (final c in selectable)
                          DropdownMenuItem(
                            value: c.id,
                            child: Text('${c.name} · ${Fmt.num_(c.totalRemainingG, decimals: 0)} g', overflow: TextOverflow.ellipsis),
                          ),
                      ],
                      validator: (v) => v == null ? l.brewsSelectCoffee : null,
                      onChanged: (v) => setState(() {
                        _coffeeId = v;
                        _bagId = null;
                      }),
                    ),
                    if (bagChoices.length > 1) ...[
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String?>(
                        key: ValueKey('bag-$_coffeeId'),
                        borderRadius: KRadius.surfaceBr,
                        initialValue: bagChoices.any((b) => b.id == _bagId) ? _bagId : null,
                        isExpanded: true,
                        decoration: InputDecoration(labelText: l.brewsBag, prefixIcon: const Icon(Icons.inventory_2_outlined)),
                        items: [
                          DropdownMenuItem(value: null, child: Text(l.brewsBagAuto)),
                          for (final b in bagChoices)
                            DropdownMenuItem(
                              value: b.id,
                              child: Text(
                                [b.status.label, '${Fmt.num_(b.remainingG)} g', if (b.roastDate != null) l.brewsBagRoasted(Fmt.date(b.roastDate))].join(' · '),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (v) => setState(() => _bagId = v),
                      ),
                    ],
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _coffeeId == null ? null : _takeLast,
                        icon: const Icon(Icons.history),
                        label: Text(l.brewsTakeLast),
                      ),
                    ),
                    const SizedBox(height: 4),
                    pair(
                      DropdownButtonFormField<String?>(
                        borderRadius: KRadius.surfaceBr,
                        initialValue: recipes.any((r) => r.id == _recipeId) ? _recipeId : null,
                        isExpanded: true,
                        decoration: InputDecoration(labelText: l.brewsRecipeOptional),
                        items: [
                          const DropdownMenuItem(value: null, child: Text('–')),
                          for (final r in recipes) DropdownMenuItem(value: r.id, child: Text(r.name, overflow: TextOverflow.ellipsis)),
                        ],
                        onChanged: (v) => setState(() {
                          _recipeId = v;
                          final r = recipes.firstWhereOrNull((e) => e.id == v);
                          if (r != null) _method = r.method;
                        }),
                      ),
                      DateField(label: l.brewsDateTime, value: _brewedAt, withTime: true, onChanged: (d) => setState(() => _brewedAt = d ?? _brewedAt)),
                    ),
                    const SizedBox(height: 16),
                    FieldLabel(l.brewsMethod),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final mth in BrewMethod.values)
                        ChoiceChip(
                          avatar: MethodIcon(mth, size: 18),
                          label: Text(mth.label),
                          selected: _method == mth,
                          side: BorderSide(color: _method == mth ? KColors.copper : KColors.border),
                          onSelected: (_) => setState(() => _method = mth),
                        ),
                    ]),
                    const SizedBox(height: 20),
                    FormSection(l.brewsParameters),
                    pair(
                      NumberField(controller: _dose, label: l.brewsDose, suffix: 'g', required: true, min: 0.1, onChanged: (_) => setState(() {})),
                      NumberField(controller: _water, label: _method.isEspresso ? l.brewsYield : l.brewsWater, suffix: 'g', required: true, onChanged: (_) => setState(() {})),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 12),
                      child: Text(
                        l.brewsRatioValue(BrewMath.ratioLabel(BrewMath.ratio(water, dose))),
                        style: TextStyle(color: KColors.copper, fontWeight: FontWeight.w600, fontFeatures: tabular),
                      ),
                    ),
                    if (overdraw)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(children: [
                          Icon(Icons.warning_amber_rounded, size: 18, color: KColors.warning),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              l.brewsOverdraw(Fmt.grams(available)),
                              style: TextStyle(fontSize: 13, color: KColors.muted),
                            ),
                          ),
                        ]),
                      ),
                    pair(
                      NumberField(controller: _temp, label: l.brewsWaterTemp, suffix: '°C', max: 100),
                      TextFormField(
                        controller: _time,
                        keyboardType: TextInputType.datetime,
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9:]'))],
                        decoration: InputDecoration(labelText: l.brewsBrewTime, hintText: l.brewsBrewTimeHint, suffixText: 'min'),
                        validator: (v) => (v != null && v.trim().isNotEmpty && _parseTime(v) == null) ? l.brewsBrewTimeFormat : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    pair(
                      Autocomplete<String>(
                        initialValue: TextEditingValue(text: _grinder.text),
                        optionsBuilder: (v) => {
                          for (final e in equipment)
                            if (e.type == EquipmentType.grinder) e.name,
                          ...commonGrinders,
                        }.where((g) => g.toLowerCase().contains(v.text.toLowerCase())),
                        onSelected: (g) => _grinder.text = g,
                        fieldViewBuilder: (c, controller, focus, _) => TextFormField(
                          controller: controller,
                          focusNode: focus,
                          onChanged: (v) => _grinder.text = v,
                          decoration: InputDecoration(labelText: l.brewsGrinder, prefixIcon: const Padding(
                            padding: EdgeInsets.all(12),
                            child: SvgIcon('assets/icons/grinder.svg', size: 20),
                          )),
                        ),
                      ),
                      TextFormField(controller: _grind, decoration: InputDecoration(labelText: l.brewsGrindSize, hintText: l.brewsGrindHint)),
                    ),
                    if (equipment.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      FieldLabel(l.equipmentUsed),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        for (final e in equipment)
                          FilterChip(
                            avatar: _equipment.contains(e.id) ? null : Icon(e.type.icon, size: 18),
                            label: Text(e.name),
                            selected: _equipment.contains(e.id),
                            onSelected: (on) => setState(() {
                              on ? _equipment.add(e.id) : _equipment.remove(e.id);
                              if (on && e.type == EquipmentType.grinder && _grinder.text.trim().isEmpty) _grinder.text = e.name;
                            }),
                          ),
                      ]),
                    ],
                    if (_method.isEspresso) ...[
                      const SizedBox(height: 12),
                      pair(
                        NumberField(controller: _pressure, label: l.brewsPressure, suffix: 'bar', max: 20),
                        NumberField(controller: _preinfusion, label: l.brewsPreinfusion, suffix: 's', max: 120),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FormSection(l.brewsSectionMeasurements),
                    pair(
                      NumberField(controller: _tds, label: 'TDS', suffix: '%', max: 30, onChanged: (_) => setState(() {})),
                      NumberField(controller: _beverage, label: l.brewsBeverage, suffix: 'g', onChanged: (_) => setState(() {})),
                    ),
                    if (extraction != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          [l.brewsExtractionValue(Fmt.num_(extraction)), if (Fmt.parse(_beverage.text) == null && !_method.isEspresso) l.brewsBeverageEstimated].join(' · '),
                          style: TextStyle(color: KColors.copper, fontWeight: FontWeight.w600, fontFeatures: tabular),
                        ),
                      ),
                    const SizedBox(height: 12),
                    pair(
                      Autocomplete<String>(
                        initialValue: TextEditingValue(text: _waterRecipe.text),
                        optionsBuilder: (v) => {for (final b in brews) if (b.waterRecipe.isNotEmpty) b.waterRecipe}
                            .where((w) => w.toLowerCase().contains(v.text.toLowerCase())),
                        onSelected: (w) => _waterRecipe.text = w,
                        fieldViewBuilder: (c, controller, focus, _) => TextFormField(
                          controller: controller,
                          focusNode: focus,
                          onChanged: (v) => _waterRecipe.text = v,
                          decoration: InputDecoration(labelText: l.brewsWaterRecipe, hintText: l.brewsWaterRecipeHint),
                        ),
                      ),
                      NumberField(controller: _hardness, label: l.brewsWaterHardness, suffix: '°dH', max: 100),
                    ),
                    const SizedBox(height: 20),
                    FormSection(l.brewsSectionRating),
                    RatingInput(value: _rating, onChanged: (v) => setState(() => _rating = v)),
                    const SizedBox(height: 12),
                    for (final key in _sensory.keys) _SensorySlider(label: sensoryLabels[key]!, value: _sensory[key]!, onChanged: (v) => setState(() => _sensory[key] = v)),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _notes,
                      minLines: 3,
                      maxLines: 8,
                      decoration: InputDecoration(
                        labelText: l.brewsNotes,
                        hintText: l.brewsNotesHint,
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: const Icon(Icons.check),
                      label: Text(l.brewsSaveBrew),
                    ),
                    const SizedBox(height: 40),
                  ]),
                ),
              ),
            ]),
          );
        },
      ),
    );
  }
}

class _SensorySlider extends StatelessWidget {
  const _SensorySlider({required this.label, required this.value, required this.onChanged});
  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(children: [
        SizedBox(width: 92, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500))),
        Expanded(
          child: Slider(
            value: value.toDouble(),
            min: 0,
            max: 5,
            divisions: 5,
            label: value == 0 ? context.l10n.brewsNotRated : '$value',
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
        SizedBox(
          width: 28,
          child: Text(value == 0 ? '–' : '$value',
              textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: tabular)),
        ),
      ]);
}
