import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/image_compress.dart';
import '../../data/models/roaster.dart';
import '../../data/repository.dart';
import '../../l10n/l10n.dart';
import '../../shared/form_fields.dart';
import '../../shared/widgets.dart';
import 'roaster_map.dart';

/// Anlegen/Bearbeiten einer Rösterei inkl. Koordinatenwahl per Karten-Klick.
class RoasterForm extends ConsumerStatefulWidget {
  const RoasterForm({super.key, this.initial});
  final Roaster? initial;

  @override
  ConsumerState<RoasterForm> createState() => _RoasterFormState();
}

class _RoasterFormState extends ConsumerState<RoasterForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _city = TextEditingController(text: widget.initial?.city);
  late final _country = TextEditingController(text: widget.initial?.country);
  late final _focus = TextEditingController(text: widget.initial?.focus);
  late final _philosophy = TextEditingController(text: widget.initial?.philosophy);
  late final _website = TextEditingController(text: widget.initial?.website);
  late final _lat = TextEditingController(text: widget.initial?.latitude?.toStringAsFixed(5) ?? '');
  late final _lng = TextEditingController(text: widget.initial?.longitude?.toStringAsFixed(5) ?? '');
  UploadImage? _image;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _city, _country, _focus, _philosophy, _website, _lat, _lng]) {
      c.dispose();
    }
    super.dispose();
  }

  LatLng? get _picked {
    final a = Fmt.parse(_lat.text);
    final b = Fmt.parse(_lng.text);
    return a == null || b == null ? null : LatLng(a, b);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final m = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final l = context.l10n;
    var web = _website.text.trim();
    if (web.isNotEmpty && !web.startsWith('http')) web = 'https://$web';
    final r = Roaster(
      id: widget.initial?.id ?? '',
      name: _name.text.trim(),
      city: _city.text.trim(),
      country: _country.text.trim(),
      focus: _focus.text.trim(),
      philosophy: _philosophy.text.trim(),
      website: web,
      latitude: _picked?.latitude,
      longitude: _picked?.longitude,
    );
    setState(() => _saving = true);
    try {
      final saved = await ref.read(repositoryProvider).saveRoaster(r, image: _image);
      nav.pop(saved);
      showMessage(m, l.roastersSaved(r.name));
    } catch (e) {
      setState(() => _saving = false);
      showMessage(m, l.commonSaveFailed('$e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final others = (ref.watch(roastersProvider).value ?? const <Roaster>[]).where((r) => r.id != widget.initial?.id).toList();
    final l = context.l10n;
    return Scaffold(
      backgroundColor: KColors.background,
      appBar: AppBar(
        backgroundColor: KColors.surface,
        leading: IconButton(tooltip: l.commonClose, icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
        title: Text(widget.initial == null ? l.roastersAdd : l.roastersEditTitle),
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
          TextFormField(
            controller: _name,
            decoration: InputDecoration(labelText: l.roastersNameLabel),
            validator: (v) => (v == null || v.trim().isEmpty) ? l.roastersNameRequired : null,
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextFormField(controller: _city, decoration: InputDecoration(labelText: l.roastersCity))),
            const SizedBox(width: 12),
            Expanded(child: TextFormField(controller: _country, decoration: InputDecoration(labelText: l.roastersCountry))),
          ]),
          const SizedBox(height: 12),
          TextFormField(controller: _focus, decoration: InputDecoration(labelText: l.roastersFocus, hintText: l.roastersFocusHint)),
          const SizedBox(height: 12),
          TextFormField(controller: _philosophy, maxLines: 3, decoration: InputDecoration(labelText: l.roastersPhilosophy, alignLabelWithHint: true)),
          const SizedBox(height: 12),
          TextFormField(controller: _website, keyboardType: TextInputType.url, decoration: InputDecoration(labelText: l.roastersWebsite)),
          const SizedBox(height: 20),
          FormSection(l.roastersSectionLocation),
          Text(l.roastersMapHint, style: const TextStyle(color: KColors.muted, fontSize: 13)),
          const SizedBox(height: 8),
          SizedBox(
            height: 260,
            child: RoasterMap(
              roasters: others,
              picked: _picked,
              onTapMap: (p) => setState(() {
                _lat.text = p.latitude.toStringAsFixed(5);
                _lng.text = p.longitude.toStringAsFixed(5);
              }),
            ),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: NumberField(controller: _lat, label: l.roastersLatitude, min: -90, max: 90, onChanged: (_) => setState(() {}))),
            const SizedBox(width: 12),
            Expanded(child: NumberField(controller: _lng, label: l.roastersLongitude, min: -180, max: 180, onChanged: (_) => setState(() {}))),
          ]),
          const SizedBox(height: 20),
          FormSection(l.roastersSectionPhoto),
          Row(children: [
            if (_image != null)
              ClipRRect(borderRadius: KRadius.surfaceBr, child: Image.memory(_image!.bytes, width: 96, height: 96, fit: BoxFit.cover)),
            if (_image != null) const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final img = await pickAndCompressImage();
                if (img != null) setState(() => _image = img);
              },
              icon: const Icon(Icons.add_a_photo_outlined),
              label: Text(_image == null && (widget.initial?.image.isEmpty ?? true) ? l.roastersPickPhoto : l.roastersReplacePhoto),
            ),
          ]),
          const SizedBox(height: 40),
        ]),
      ),
    );
  }
}
