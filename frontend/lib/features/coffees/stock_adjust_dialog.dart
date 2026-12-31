import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models/bag.dart';
import '../../data/models/coffee.dart';
import '../../data/models/stock_adjustment.dart';
import '../../data/repository.dart';
import '../../l10n/l10n.dart';
import '../../shared/form_fields.dart';
import '../../shared/widgets.dart';

/// Bestand ohne Brühung ändern (verschüttet, verschenkt, Mühle eingestellt).
/// Bei „Korrektur“ wird der gewogene Rest eingegeben, sonst die Entnahme.
class StockAdjustDialog extends ConsumerStatefulWidget {
  const StockAdjustDialog({super.key, required this.coffee, required this.bag});
  final Coffee coffee;
  final Bag bag;

  @override
  ConsumerState<StockAdjustDialog> createState() => _StockAdjustDialogState();
}

class _StockAdjustDialogState extends ConsumerState<StockAdjustDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  AdjustmentReason _reason = AdjustmentReason.dialIn;
  bool _saving = false;

  bool get _isCorrection => _reason == AdjustmentReason.correction;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final m = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final l = context.l10n;
    final value = Fmt.parse(_amount.text)!;
    final amount = _isCorrection ? widget.bag.remainingG - value : value;
    if (amount.abs() < 0.05) return nav.pop();
    setState(() => _saving = true);
    try {
      final saved = await ref.read(repositoryProvider).adjustStock(
            StockAdjustment(bagId: widget.bag.id, amountG: amount, reason: _reason, note: _note.text.trim(), adjustedAt: DateTime.now()),
          );
      nav.pop();
      showMessage(m, l.coffeesAdjustDone(Fmt.grams((widget.bag.remainingG - saved.amountG).clamp(0, double.infinity))));
    } catch (e) {
      if (mounted) setState(() => _saving = false);
      showMessage(m, l.commonSaveFailed('$e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.coffeesAdjustTitle),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(l.coffeesAdjustCurrent(widget.coffee.name, Fmt.grams(widget.bag.remainingG)), style: TextStyle(color: KColors.muted)),
              const SizedBox(height: 14),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final r in AdjustmentReason.values)
                  ChoiceChip(label: Text(r.label), selected: _reason == r, onSelected: (_) => setState(() => _reason = r)),
              ]),
              const SizedBox(height: 14),
              NumberField(
                controller: _amount,
                label: _isCorrection ? l.coffeesAdjustNewRemaining : l.coffeesAdjustAmount,
                suffix: 'g',
                required: true,
                min: _isCorrection ? 0 : 0.1,
              ),
              const SizedBox(height: 12),
              TextFormField(controller: _note, maxLength: 500, decoration: InputDecoration(labelText: l.coffeesAdjustNote, counterText: '')),
            ]),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.commonCancel)),
        FilledButton(onPressed: _saving ? null : _save, child: Text(l.commonSave)),
      ],
    );
  }
}
