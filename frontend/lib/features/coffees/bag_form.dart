import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../data/models/bag.dart';
import '../../data/models/coffee.dart';
import '../../data/models/enums.dart';
import '../../data/repository.dart';
import '../../l10n/l10n.dart';
import '../../shared/form_fields.dart';
import '../../shared/widgets.dart';

/// Eingaben einer Packung; im Sortenformular (erste Packung) und im
/// Packungsdialog (Nachkauf, Bearbeiten) verwendet.
class BagInput {
  BagInput(Bag? initial, {double defaultSize = 250, CoffeeStatus defaultStatus = CoffeeStatus.active})
      : _base = initial ?? const Bag(),
        isNew = initial == null || initial.id.isEmpty,
        size = TextEditingController(text: Fmt.num_(initial?.sizeG ?? defaultSize)),
        remaining = TextEditingController(text: Fmt.num_(initial?.remainingG ?? defaultSize)),
        price = TextEditingController(text: initial?.priceEur == null ? '' : Fmt.num_(initial!.priceEur, decimals: 2)),
        purchaseDate = initial == null ? DateTime.now() : initial.purchaseDate,
        roastDate = initial?.roastDate,
        status = initial?.status ?? defaultStatus;

  final Bag _base;
  final bool isNew;
  final TextEditingController size;
  final TextEditingController remaining;
  final TextEditingController price;
  DateTime? purchaseDate;
  DateTime? roastDate;
  CoffeeStatus status;

  Bag toBag() {
    final sizeG = Fmt.parse(size.text) ?? 250;
    return _base.copyWith(
      sizeG: sizeG,
      remainingG: status == CoffeeStatus.empty ? 0 : (isNew ? sizeG : Fmt.parse(remaining.text) ?? _base.remainingG),
      priceEur: () => Fmt.parse(price.text),
      purchaseDate: () => purchaseDate,
      roastDate: () => roastDate,
      status: status,
    );
  }

  void dispose() {
    size.dispose();
    remaining.dispose();
    price.dispose();
  }
}

class BagFields extends StatefulWidget {
  const BagFields({super.key, required this.input});
  final BagInput input;

  @override
  State<BagFields> createState() => _BagFieldsState();
}

class _BagFieldsState extends State<BagFields> {
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final i = widget.input;
    final wide = MediaQuery.sizeOf(context).width >= 560;
    Widget pair(Widget a, Widget b) => wide
        ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: a), const SizedBox(width: 12), Expanded(child: b)])
        : Column(children: [a, const SizedBox(height: 12), b]);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      pair(
        DateField(label: l.coffeesPurchaseDate, value: i.purchaseDate, onChanged: (d) => setState(() => i.purchaseDate = d)),
        DateField(label: l.coffeesRoastDate, value: i.roastDate, onChanged: (d) => setState(() => i.roastDate = d)),
      ),
      const SizedBox(height: 12),
      pair(
        NumberField(controller: i.size, label: l.coffeesBagSize, suffix: 'g', required: true),
        NumberField(controller: i.price, label: l.coffeesPrice, suffix: '€'),
      ),
      if (!i.isNew) ...[
        const SizedBox(height: 12),
        NumberField(controller: i.remaining, label: l.coffeesRemainingCorrection, suffix: 'g'),
      ],
      const SizedBox(height: 16),
      FieldLabel(l.coffeesStatus),
      SegmentedButton<CoffeeStatus>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: CoffeeStatus.active, label: Text(l.coffeesFilterActive), icon: const Icon(Icons.coffee_maker_outlined)),
          ButtonSegment(value: CoffeeStatus.stock, label: Text(l.coffeesFilterStock), icon: const Icon(Icons.inventory_2_outlined)),
          ButtonSegment(value: CoffeeStatus.empty, label: Text(l.coffeesFilterEmpty), icon: const Icon(Icons.archive_outlined)),
        ],
        selected: {i.status},
        onSelectionChanged: (s) => setState(() => i.status = s.first),
      ),
    ]);
  }
}

/// Dialog für einen Nachkauf ([bag] == null) oder zum Bearbeiten einer Packung.
class BagFormDialog extends ConsumerStatefulWidget {
  const BagFormDialog({super.key, required this.coffee, this.bag});
  final Coffee coffee;
  final Bag? bag;

  @override
  ConsumerState<BagFormDialog> createState() => _BagFormDialogState();
}

class _BagFormDialogState extends ConsumerState<BagFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _input = BagInput(
    widget.bag,
    defaultSize: widget.coffee.bagSizeG > 0 ? widget.coffee.bagSizeG : 250,
    defaultStatus: CoffeeStatus.stock,
  );
  bool _saving = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final m = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final l = context.l10n;
    setState(() => _saving = true);
    try {
      await ref.read(repositoryProvider).saveBag(_input.toBag().copyWith(coffeeId: widget.coffee.id));
      nav.pop();
      showMessage(m, _input.isNew ? l.coffeesBagAdded(widget.coffee.name) : l.coffeesChangesSaved);
    } catch (e) {
      if (mounted) setState(() => _saving = false);
      showMessage(m, l.commonSaveFailed('$e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(_input.isNew ? l.coffeesBagAdd : l.coffeesBagEdit),
      content: SizedBox(
        width: 520,
        child: Form(key: _formKey, child: SingleChildScrollView(child: Padding(padding: const EdgeInsets.only(top: 8), child: BagFields(input: _input)))),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.commonCancel)),
        FilledButton(onPressed: _saving ? null : _save, child: Text(l.commonSave)),
      ],
    );
  }
}
