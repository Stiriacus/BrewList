import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brew_math.dart';
import '../../core/constants.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models/brew.dart';
import '../../data/models/coffee.dart';
import '../../data/models/enums.dart';
import '../../data/repository.dart';
import '../../data/settings_store.dart';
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

  Brew? _original;
  bool _ready = false;
  bool _saving = false;
  String? _coffeeId;
  String? _recipeId;
  BrewMethod _method = BrewMethod.v60;
  DateTime _brewedAt = DateTime.now();
  double _rating = 0;
  final _sensory = <String, int>{'Säure': 0, 'Süße': 0, 'Körper': 0, 'Bitterkeit': 0, 'Aroma': 0};

  @override
  void dispose() {
    for (final c in [_dose, _water, _temp, _grinder, _grind, _time, _notes]) {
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
        _brewedAt = b.brewedAt;
        _rating = b.rating;
        _notes.text = b.notes;
        _sensory
          ..['Säure'] = b.acidity
          ..['Süße'] = b.sweetness
          ..['Körper'] = b.body
          ..['Bitterkeit'] = b.bitterness
          ..['Aroma'] = b.aroma;
        _applyDraft(BrewDraft.fromBrew(b));
        return;
      }
    }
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
    if (d.brewTimeSec != null) _time.text = Fmt.duration(d.brewTimeSec);
  }

  Future<void> _takeLast() async {
    final m = ScaffoldMessenger.of(context);
    if (_coffeeId == null) return;
    final Brew? last;
    try {
      last = await ref.read(repositoryProvider).lastBrewFor(_coffeeId!);
    } catch (e) {
      showMessage(m, 'Fehler: $e');
      return;
    }
    if (!mounted) return;
    final found = last;
    if (found == null) {
      showMessage(m, 'Für diese Sorte gibt es noch keine Brühung.');
      return;
    }
    setState(() => _applyDraft(BrewDraft.fromBrew(found)));
    showMessage(m, 'Parameter vom ${Fmt.dateTime(found.brewedAt)} übernommen');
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
    final repo = ref.read(repositoryProvider);
    final brew = Brew(
      id: _original?.id ?? '',
      coffeeId: _coffeeId!,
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
      acidity: _sensory['Säure']!,
      sweetness: _sensory['Süße']!,
      body: _sensory['Körper']!,
      bitterness: _sensory['Bitterkeit']!,
      aroma: _sensory['Aroma']!,
      notes: _notes.text.trim(),
    );
    setState(() => _saving = true);
    try {
      final res = await repo.saveBrew(brew, previous: _original);
      router.go('/log/${res.brew.id}');
      final depleted = res.depleted.firstOrNull;
      if (depleted != null) {
        showMessage(
          m,
          '„${depleted.name}“ ist aufgebraucht (Bestand ≤ 0 g).',
          action: SnackBarAction(label: 'Ins Archiv', onPressed: () => repo.setStatus(depleted, CoffeeStatus.empty)),
        );
      } else {
        showMessage(m, _original == null ? 'Brühung gespeichert – ${Fmt.grams(brew.doseG)} vom Bestand abgezogen' : 'Änderungen gespeichert');
      }
    } catch (e) {
      setState(() => _saving = false);
      showMessage(m, 'Speichern fehlgeschlagen: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final brewsAsync = ref.watch(brewsProvider);
    final coffees = ref.watch(coffeesProvider).value ?? const <Coffee>[];
    final recipes = ref.watch(recipesProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editId == null ? 'Brühung loggen' : 'Brühung bearbeiten'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.check),
              label: Text(_saving ? 'Speichert…' : 'Speichern'),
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
          final available = selected == null
              ? null
              : selected.remainingG + (_original?.coffeeId == selected.id ? _original!.refundableG : 0);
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
                    const FormSection('Kaffee & Rezept'),
                    DropdownButtonFormField<String>(
                      borderRadius: KRadius.surfaceBr,
                      initialValue: selectable.any((c) => c.id == _coffeeId) ? _coffeeId : null,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Kaffee *', prefixIcon: Icon(Icons.coffee_outlined)),
                      items: [
                        for (final c in selectable)
                          DropdownMenuItem(
                            value: c.id,
                            child: Text('${c.name} · ${Fmt.num_(c.remainingG, decimals: 0)} g', overflow: TextOverflow.ellipsis),
                          ),
                      ],
                      validator: (v) => v == null ? 'Bitte eine Sorte wählen' : null,
                      onChanged: (v) => setState(() => _coffeeId = v),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _coffeeId == null ? null : _takeLast,
                        icon: const Icon(Icons.history),
                        label: const Text('Letzte Parameter dieser Sorte übernehmen'),
                      ),
                    ),
                    const SizedBox(height: 4),
                    pair(
                      DropdownButtonFormField<String?>(
                        borderRadius: KRadius.surfaceBr,
                        initialValue: recipes.any((r) => r.id == _recipeId) ? _recipeId : null,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Rezept (optional)'),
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
                      DateField(label: 'Zeitpunkt', value: _brewedAt, withTime: true, onChanged: (d) => setState(() => _brewedAt = d ?? _brewedAt)),
                    ),
                    const SizedBox(height: 16),
                    const FieldLabel('Methode'),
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
                    const FormSection('Parameter'),
                    pair(
                      NumberField(controller: _dose, label: 'Dosis', suffix: 'g', required: true, min: 0.1, onChanged: (_) => setState(() {})),
                      NumberField(controller: _water, label: _method.isEspresso ? 'Ertrag' : 'Wasser', suffix: 'g', required: true, onChanged: (_) => setState(() {})),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 12),
                      child: Text(
                        'Ratio: ${BrewMath.ratioLabel(BrewMath.ratio(water, dose))}',
                        style: const TextStyle(color: KColors.copper, fontWeight: FontWeight.w600, fontFeatures: tabular),
                      ),
                    ),
                    if (overdraw)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(children: [
                          const Icon(Icons.warning_amber_rounded, size: 18, color: KColors.warning),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Nur noch ${Fmt.grams(available)} im Bestand – es werden höchstens ${Fmt.grams(available)} abgezogen.',
                              style: const TextStyle(fontSize: 13, color: KColors.muted),
                            ),
                          ),
                        ]),
                      ),
                    pair(
                      NumberField(controller: _temp, label: 'Wassertemperatur', suffix: '°C', max: 100),
                      TextFormField(
                        controller: _time,
                        keyboardType: TextInputType.datetime,
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9:]'))],
                        decoration: const InputDecoration(labelText: 'Brühzeit', hintText: 'm:ss, z. B. 2:45', suffixText: 'min'),
                        validator: (v) => (v != null && v.trim().isNotEmpty && _parseTime(v) == null) ? 'Format m:ss' : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    pair(
                      Autocomplete<String>(
                        initialValue: TextEditingValue(text: _grinder.text),
                        optionsBuilder: (v) => commonGrinders.where((g) => g.toLowerCase().contains(v.text.toLowerCase())),
                        onSelected: (g) => _grinder.text = g,
                        fieldViewBuilder: (c, controller, focus, _) => TextFormField(
                          controller: controller,
                          focusNode: focus,
                          onChanged: (v) => _grinder.text = v,
                          decoration: const InputDecoration(labelText: 'Mühle', prefixIcon: Padding(
                            padding: EdgeInsets.all(12),
                            child: SvgIcon('assets/icons/grinder.svg', size: 20),
                          )),
                        ),
                      ),
                      TextFormField(controller: _grind, decoration: const InputDecoration(labelText: 'Mahlgrad', hintText: 'z. B. 22 Klicks')),
                    ),
                    const SizedBox(height: 20),
                    const FormSection('Bewertung & Sensorik'),
                    RatingInput(value: _rating, onChanged: (v) => setState(() => _rating = v)),
                    const SizedBox(height: 12),
                    for (final key in _sensory.keys) _SensorySlider(label: key, value: _sensory[key]!, onChanged: (v) => setState(() => _sensory[key] = v)),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _notes,
                      minLines: 3,
                      maxLines: 8,
                      decoration: const InputDecoration(
                        labelText: 'Notizen',
                        hintText: 'Geschmackseindrücke, Anpassungen für das nächste Mal…',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: const Icon(Icons.check),
                      label: const Text('Brühung speichern'),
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
            label: value == 0 ? 'nicht bewertet' : '$value',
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
