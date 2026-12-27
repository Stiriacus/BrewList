import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/external_coffee_api.dart';
import '../../data/image_compress.dart';
import '../../data/models/coffee.dart';
import '../../data/models/enums.dart';
import '../../data/models/roaster.dart';
import '../../data/repository.dart';
import '../../l10n/l10n.dart';
import '../../shared/form_fields.dart';
import '../../shared/widgets.dart';

/// Modal (Tablet/PC) bzw. Vollbild (Handy): „Aus Liste importieren“ + „Ergänzen / Manuell“.
class CoffeeFormModal extends ConsumerStatefulWidget {
  const CoffeeFormModal({super.key, this.initial});
  final Coffee? initial;

  @override
  ConsumerState<CoffeeFormModal> createState() => _CoffeeFormModalState();
}

class _CoffeeFormModalState extends ConsumerState<CoffeeFormModal> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this, initialIndex: widget.initial == null ? 0 : 1);
  final _formKey = GlobalKey<FormState>();

  late final _name = TextEditingController(text: widget.initial?.name);
  late final _roaster = TextEditingController(text: widget.initial?.roasterName);
  late final _country = TextEditingController(text: widget.initial?.originCountry);
  late final _region = TextEditingController(text: widget.initial?.originRegion);
  late final _altitude = TextEditingController(text: widget.initial?.altitude);
  late final _bag = TextEditingController(text: Fmt.num_(widget.initial?.bagSizeG ?? 250, decimals: 1));
  late final _remaining = TextEditingController(text: Fmt.num_(widget.initial?.remainingG ?? 250, decimals: 1));
  late final _price = TextEditingController(
      text: widget.initial?.priceEur == null ? '' : Fmt.num_(widget.initial!.priceEur, decimals: 2));

  late String? _roasterId = widget.initial?.roasterId;
  late Process? _process = widget.initial?.process;
  late RoastLevel? _roast = widget.initial?.roastLevel;
  late List<String> _notes = [...?widget.initial?.tastingNotes];
  late DateTime? _purchase = widget.initial?.purchaseDate ?? (widget.initial == null ? DateTime.now() : null);
  late DateTime? _roastDate = widget.initial?.roastDate;
  late CoffeeStatus _status = widget.initial?.status ?? CoffeeStatus.active;
  late String? _externalId = widget.initial?.externalSourceId;
  UploadImage? _image;
  bool _removeImage = false;
  bool _saving = false;

  bool get _editing => widget.initial != null && widget.initial!.id.isNotEmpty;

  @override
  void dispose() {
    for (final c in [_name, _roaster, _country, _region, _altitude, _bag, _remaining, _price]) {
      c.dispose();
    }
    _tabs.dispose();
    super.dispose();
  }

  void _applyTemplate(CoffeeTemplate t) {
    final roasters = ref.read(roastersProvider).value ?? const <Roaster>[];
    final match = roasters.firstWhereOrNull((r) => r.name.toLowerCase() == t.roasterName.toLowerCase());
    setState(() {
      _name.text = t.name;
      if (t.roasterName.isNotEmpty) _roaster.text = t.roasterName;
      _roasterId = match?.id ?? _roasterId;
      _country.text = t.originCountry;
      _region.text = t.originRegion;
      _altitude.text = t.altitude;
      _process = t.process;
      _roast = t.roastLevel;
      _notes = [...t.tastingNotes];
      _externalId = t.sourceId.isEmpty ? null : t.sourceId;
    });
    _tabs.animateTo(1);
  }

  Future<void> _pickImage() async {
    final m = ScaffoldMessenger.of(context);
    final l = context.l10n;
    try {
      final img = await pickAndCompressImage();
      if (img != null) {
        setState(() {
          _image = img;
          _removeImage = false;
        });
      }
    } catch (e) {
      showMessage(m, l.coffeesImageLoadFailed('$e'));
    }
  }

  Future<void> _save() async {
    final m = ScaffoldMessenger.of(context);
    final l = context.l10n;
    // Auf dem Import-Tab ist das Formular evtl. noch nicht aufgebaut.
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      if (_name.text.trim().isEmpty) {
        showMessage(m, l.coffeesPickFirst);
      }
      _tabs.animateTo(1);
      return;
    }
    final nav = Navigator.of(context);
    final bag = Fmt.parse(_bag.text) ?? 250;
    final base = widget.initial ?? const Coffee(name: '');
    final coffee = base.copyWith(
      name: _name.text.trim(),
      roasterName: _roaster.text.trim(),
      roasterId: () => _roasterId,
      originCountry: _country.text.trim(),
      originRegion: _region.text.trim(),
      altitude: _altitude.text.trim(),
      process: () => _process,
      roastLevel: () => _roast,
      tastingNotes: _notes,
      purchaseDate: () => _purchase,
      roastDate: () => _roastDate,
      bagSizeG: bag,
      remainingG: _editing ? (Fmt.parse(_remaining.text) ?? base.remainingG) : bag,
      priceEur: () => Fmt.parse(_price.text),
      status: _status,
      externalSourceId: _externalId,
    );
    setState(() => _saving = true);
    try {
      await ref.read(repositoryProvider).saveCoffee(coffee, image: _image, removeImage: _removeImage);
      nav.pop();
      showMessage(m, _editing ? l.coffeesChangesSaved : l.coffeesAdded(coffee.name));
    } catch (e) {
      setState(() => _saving = false);
      showMessage(m, l.commonSaveFailed('$e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: KColors.background,
      appBar: AppBar(
        backgroundColor: KColors.surface,
        title: Text(_editing ? l.coffeesEditTitle : l.coffeesAdd),
        leading: IconButton(tooltip: l.commonClose, icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? l.commonSaving : l.commonSave)),
          ),
        ],
        bottom: TabBar(controller: _tabs, tabs: [
          Tab(icon: const Icon(Icons.travel_explore), text: l.coffeesTabImport),
          Tab(icon: const Icon(Icons.edit_note), text: l.coffeesTabManual),
        ]),
      ),
      body: TabBarView(controller: _tabs, children: [
        _ImportTab(onPick: _applyTemplate),
        Form(key: _formKey, child: _manual(context)),
      ]),
    );
  }

  Widget _manual(BuildContext context) {
    final roasters = ref.watch(roastersProvider).value ?? const <Roaster>[];
    final wide = MediaQuery.sizeOf(context).width >= 560;
    final l = context.l10n;
    Widget pair(Widget a, Widget b) => wide
        ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: a), const SizedBox(width: 12), Expanded(child: b)])
        : Column(children: [a, const SizedBox(height: 12), b]);

    return ListView(padding: const EdgeInsets.all(20), children: [
      FormSection(l.coffeesSectionBasics),
      TextFormField(
        controller: _name,
        decoration: InputDecoration(labelText: l.coffeesNameLabel),
        textInputAction: TextInputAction.next,
        validator: (v) => (v == null || v.trim().isEmpty) ? l.coffeesNameRequired : null,
      ),
      const SizedBox(height: 12),
      Autocomplete<Roaster>(
        initialValue: TextEditingValue(text: _roaster.text),
        displayStringForOption: (r) => r.name,
        optionsBuilder: (v) => roasters.where((r) => r.name.toLowerCase().contains(v.text.toLowerCase())),
        onSelected: (r) => setState(() {
          _roaster.text = r.name;
          _roasterId = r.id;
        }),
        fieldViewBuilder: (context, controller, focus, onSubmit) => TextFormField(
          controller: controller,
          focusNode: focus,
          onChanged: (v) {
            _roaster.text = v;
            final match = roasters.firstWhereOrNull((r) => r.name.toLowerCase() == v.trim().toLowerCase());
            setState(() => _roasterId = match?.id);
          },
          decoration: InputDecoration(
            labelText: l.coffeesRoaster,
            helperText: _roasterId != null ? l.coffeesRoasterLinked : l.coffeesRoasterHelper,
            suffixIcon: _roasterId != null ? const Icon(Icons.link, color: KColors.copper) : null,
          ),
        ),
      ),
      const SizedBox(height: 12),
      pair(
        TextFormField(controller: _country, decoration: InputDecoration(labelText: l.coffeesCountry)),
        TextFormField(controller: _region, decoration: InputDecoration(labelText: l.coffeesRegion)),
      ),
      const SizedBox(height: 12),
      pair(
        TextFormField(controller: _altitude, decoration: InputDecoration(labelText: l.coffeesAltitude, hintText: l.coffeesAltitudeHint)),
        DropdownButtonFormField<Process?>(
          borderRadius: KRadius.surfaceBr,
          initialValue: _process,
          decoration: InputDecoration(labelText: l.coffeesProcess),
          items: [
            const DropdownMenuItem(value: null, child: Text('–')),
            for (final p in Process.values) DropdownMenuItem(value: p, child: Text(p.label)),
          ],
          onChanged: (v) => setState(() => _process = v),
        ),
      ),
      const SizedBox(height: 16),
      FieldLabel(l.coffeesRoastLevel),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final r in RoastLevel.values)
          ChoiceChip(
            label: Text(r.label),
            selected: _roast == r,
            side: BorderSide(color: _roast == r ? KColors.copper : KColors.border),
            onSelected: (s) => setState(() => _roast = s ? r : null),
          ),
      ]),
      const SizedBox(height: 16),
      FieldLabel(l.coffeesTastingNotes),
      TagInput(values: _notes, suggestions: commonTastingNotes, onChanged: (v) => setState(() => _notes = v)),
      const SizedBox(height: 20),
      FormSection(l.coffeesSectionPurchase),
      pair(
        DateField(label: l.coffeesPurchaseDate, value: _purchase, onChanged: (d) => setState(() => _purchase = d)),
        DateField(label: l.coffeesRoastDate, value: _roastDate, onChanged: (d) => setState(() => _roastDate = d)),
      ),
      const SizedBox(height: 12),
      pair(
        NumberField(controller: _bag, label: l.coffeesBagSize, suffix: 'g', required: true),
        NumberField(controller: _price, label: l.coffeesPrice, suffix: '€'),
      ),
      if (_editing) ...[
        const SizedBox(height: 12),
        NumberField(controller: _remaining, label: l.coffeesRemainingCorrection, suffix: 'g'),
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
        selected: {_status},
        onSelectionChanged: (s) => setState(() => _status = s.first),
      ),
      const SizedBox(height: 20),
      FormSection(l.coffeesSectionPhoto),
      _ImagePickerRow(
        image: _image,
        hasExisting: (widget.initial?.image.isNotEmpty ?? false) && !_removeImage,
        existing: widget.initial,
        onPick: _pickImage,
        onRemove: () => setState(() {
          _image = null;
          _removeImage = widget.initial?.image.isNotEmpty ?? false;
        }),
      ),
      const SizedBox(height: 40),
    ]);
  }
}

class _ImagePickerRow extends StatelessWidget {
  const _ImagePickerRow({required this.image, required this.hasExisting, required this.existing, required this.onPick, required this.onRemove});
  final UploadImage? image;
  final bool hasExisting;
  final Coffee? existing;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    Widget preview;
    if (image != null) {
      preview = Image.memory(image!.bytes, fit: BoxFit.cover);
    } else if (hasExisting && existing != null) {
      preview = CoffeeImage(coffee: existing!);
    } else {
      preview = const ColoredBox(color: KColors.surfaceAlt, child: Icon(Icons.photo_camera_outlined, color: KColors.muted));
    }
    final l = context.l10n;
    return Row(children: [
      ClipRRect(borderRadius: KRadius.surfaceBr, child: SizedBox(width: 96, height: 96, child: preview)),
      const SizedBox(width: 16),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          OutlinedButton.icon(
            onPressed: onPick,
            icon: const Icon(Icons.add_a_photo_outlined),
            label: Text(image != null || hasExisting ? l.coffeesReplacePhoto : l.coffeesChoosePhoto),
          ),
          if (image != null || hasExisting)
            TextButton.icon(onPressed: onRemove, icon: const Icon(Icons.delete_outline), label: Text(l.coffeesRemove)),
          Text(l.coffeesPhotoHint, style: const TextStyle(fontSize: 12, color: KColors.muted)),
        ]),
      ),
    ]);
  }
}

class _ImportTab extends ConsumerStatefulWidget {
  const _ImportTab({required this.onPick});
  final ValueChanged<CoffeeTemplate> onPick;

  @override
  ConsumerState<_ImportTab> createState() => _ImportTabState();
}

class _ImportTabState extends ConsumerState<_ImportTab> {
  final _q = TextEditingController();
  Timer? _debounce;
  List<CoffeeTemplate> _items = const [];
  bool _loading = true;
  bool _fallback = false;

  @override
  void initState() {
    super.initState();
    _search();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _q.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    setState(() => _loading = true);
    final res = await ref.read(externalCoffeeApiProvider).search(_q.text);
    if (!mounted) return;
    setState(() {
      _items = res.items;
      _fallback = res.usedFallback;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasApi = ref.watch(externalCoffeeApiProvider).apiUrl.isNotEmpty;
    final l = context.l10n;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        child: TextField(
          controller: _q,
          autofocus: isWide(context),
          decoration: InputDecoration(
            hintText: l.coffeesImportSearchHint,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (_) {
            _debounce?.cancel();
            _debounce = Timer(const Duration(milliseconds: 300), _search);
          },
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(children: [
          Icon(_fallback || !hasApi ? Icons.offline_bolt_outlined : Icons.cloud_done_outlined, size: 16, color: KColors.muted),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              !hasApi
                  ? l.coffeesImportLocal(_items.length)
                  : _fallback
                      ? l.coffeesImportFallback
                      : l.coffeesImportExternal,
              style: const TextStyle(fontSize: 12.5, color: KColors.muted),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 8),
      Expanded(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _items.isEmpty
                ? EmptyState(title: l.coffeesNoResults, message: l.coffeesImportEmptyMessage(l.coffeesTabManual))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                    itemCount: _items.length,
                    separatorBuilder: (_, _) => const Divider(indent: 12, endIndent: 12),
                    itemBuilder: (_, i) {
                      final t = _items[i];
                      return ListTile(
                        onTap: () => widget.onPick(t),
                        title: Text(t.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          [
                            if (t.roasterName.isNotEmpty) t.roasterName,
                            [t.originCountry, t.originRegion].where((e) => e.isNotEmpty).join(', '),
                            ?t.process?.label,
                            ?t.roastLevel?.label,
                            if (t.tastingNotes.isNotEmpty) t.tastingNotes.join(', '),
                          ].where((e) => e.isNotEmpty).join(' · '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.download_outlined, color: KColors.copper),
                      );
                    },
                  ),
      ),
    ]);
  }
}
