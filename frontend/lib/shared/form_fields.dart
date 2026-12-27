import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../l10n/l10n.dart';

class FormSection extends StatelessWidget {
  const FormSection(this.title, {super.key});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: [
          Container(width: 3, height: 18, color: KColors.copper),
          const SizedBox(width: 8),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
        ]),
      );
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(fontSize: 13, color: KColors.muted, fontWeight: FontWeight.w500)),
      );
}

/// Zahlenfeld mit deutschem Dezimalkomma.
class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.controller,
    required this.label,
    this.suffix,
    this.required = false,
    this.onChanged,
    this.min,
    this.max,
  });

  final TextEditingController controller;
  final String label;
  final String? suffix;
  final bool required;
  final ValueChanged<double?>? onChanged;
  final double? min;
  final double? max;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
        style: const TextStyle(fontFeatures: tabular),
        decoration: InputDecoration(labelText: label, suffixText: suffix),
        onChanged: onChanged == null ? null : (v) => onChanged!(Fmt.parse(v)),
        validator: (v) {
          final n = Fmt.parse(v);
          final l = context.l10n;
          if (v == null || v.trim().isEmpty) return required ? l.sharedRequired : null;
          if (n == null) return l.sharedInvalidNumber;
          if (min != null && n < min!) return l.sharedMin(Fmt.num_(min));
          if (max != null && n > max!) return l.sharedMax(Fmt.num_(max));
          return null;
        },
      );
}

/// Datumsauswahl als schreibgeschütztes Feld mit Kalender-Dialog.
class DateField extends StatelessWidget {
  const DateField({super.key, required this.label, required this.value, required this.onChanged, this.withTime = false});
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final bool withTime;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      helpText: context.l10n.sharedDatePickerHelp,
      initialDate: value ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 2),
    );
    if (d == null) return;
    if (!withTime || !context.mounted) {
      onChanged(d);
      return;
    }
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(value ?? now));
    onChanged(DateTime(d.year, d.month, d.day, t?.hour ?? 0, t?.minute ?? 0));
  }

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: KRadius.controlBr,
        onTap: () => _pick(context),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            suffixIcon: value != null && !withTime
                ? IconButton(tooltip: context.l10n.sharedClear, icon: const Icon(Icons.close, size: 18), onPressed: () => onChanged(null))
                : const Icon(Icons.calendar_today_outlined, size: 18),
          ),
          child: Text(
            value == null ? '–' : (withTime ? Fmt.dateTime(value!) : Fmt.date(value)),
            style: const TextStyle(fontFeatures: tabular),
          ),
        ),
      );
}

/// Chips-Eingabe für Geschmacksnoten mit Vorschlägen.
class TagInput extends StatefulWidget {
  const TagInput({super.key, required this.values, required this.onChanged, this.suggestions = const []});
  final List<String> values;
  final ValueChanged<List<String>> onChanged;
  final List<String> suggestions;

  @override
  State<TagInput> createState() => _TagInputState();
}

class _TagInputState extends State<TagInput> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _add(String v) {
    final parts = v.split(RegExp(r'[,;]')).map((e) => e.trim()).where((e) => e.isNotEmpty);
    final next = [...widget.values];
    for (final p in parts) {
      if (!next.any((e) => e.toLowerCase() == p.toLowerCase())) next.add(p);
    }
    _c.clear();
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final open = widget.suggestions.where((s) => !widget.values.any((v) => v.toLowerCase() == s.toLowerCase())).take(10);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (widget.values.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Wrap(spacing: 6, runSpacing: 6, children: [
            for (final v in widget.values)
              InputChip(
                label: Text(v),
                selected: true,
                onDeleted: () => widget.onChanged([...widget.values]..remove(v)),
              ),
          ]),
        ),
      TextField(
        controller: _c,
        decoration: InputDecoration(
          hintText: context.l10n.sharedTagHint,
          suffixIcon: IconButton(tooltip: context.l10n.commonAdd, icon: const Icon(Icons.add), onPressed: () => _add(_c.text)),
        ),
        onSubmitted: _add,
      ),
      if (open.isNotEmpty) ...[
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final s in open)
            ActionChip(
              label: Text('+ $s', style: const TextStyle(fontSize: 12.5)),
              onPressed: () => _add(s),
            ),
        ]),
      ],
    ]);
  }
}
