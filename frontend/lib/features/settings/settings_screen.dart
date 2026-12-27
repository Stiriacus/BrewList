import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/export_service.dart';
import '../../data/models/enums.dart';
import '../../data/models/shopping_item.dart';
import '../../data/pb_client.dart';
import '../../data/repository.dart';
import '../../data/scale/scale_service.dart';
import '../../data/settings_store.dart';
import '../../shared/form_fields.dart';
import '../../shared/responsive_scaffold.dart';
import '../../shared/widgets.dart';
import 'demo_data.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    const shopping = _ShoppingCard();
    const equipment = _EquipmentCard();
    const data = _DataCard();
    const system = _SystemCard();

    return Scaffold(
      body: PageBody(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const PageHeader(
            title: 'Einstellungen',
            trailingIcon: Icon(Icons.settings, color: KColors.copper, size: 22),
          ),
          Expanded(
            child: width >= 1150
                ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Expanded(child: SingleChildScrollView(child: shopping)),
                    const SizedBox(width: 16),
                    const Expanded(child: SingleChildScrollView(child: equipment)),
                    const SizedBox(width: 16),
                    Expanded(child: SingleChildScrollView(child: Column(children: const [data, SizedBox(height: 16), system]))),
                  ])
                : ListView(padding: const EdgeInsets.only(bottom: 24), children: const [
                    shopping,
                    SizedBox(height: 16),
                    equipment,
                    SizedBox(height: 16),
                    data,
                    SizedBox(height: 16),
                    system,
                  ]),
          ),
        ]),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.icon, required this.title, required this.subtitle, required this.child});
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: KColors.copperTint, borderRadius: KRadius.controlBr),
              child: Icon(icon, color: KColors.copper, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                Text(subtitle, style: const TextStyle(fontSize: 13, color: KColors.muted)),
              ]),
            ),
          ]),
          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider()),
          child,
        ]),
      );
}

// ------------------------------------------------------------ Einkaufsliste

class _ShoppingCard extends ConsumerWidget {
  const _ShoppingCard();

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final name = TextEditingController();
    final roaster = TextEditingController();
    final size = TextEditingController(text: '250');
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Zur Einkaufsliste'),
        content: SizedBox(
          width: 380,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: name, autofocus: true, decoration: const InputDecoration(labelText: 'Kaffee *')),
            const SizedBox(height: 10),
            TextField(controller: roaster, decoration: const InputDecoration(labelText: 'Rösterei')),
            const SizedBox(height: 10),
            NumberField(controller: size, label: 'Packungsgröße', suffix: 'g'),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Abbrechen')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hinzufügen')),
        ],
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty) {
      await ref.read(repositoryProvider).saveShoppingItem(ShoppingItem(
            coffeeName: name.text.trim(),
            roasterName: roaster.text.trim(),
            targetSizeG: Fmt.parse(size.text) ?? 250,
          ));
    }
    name.dispose();
    roaster.dispose();
    size.dispose();
  }

  Future<void> _toStock(BuildContext context, WidgetRef ref, ShoppingItem i) async {
    final m = ScaffoldMessenger.of(context);
    final price = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('„${i.coffeeName}“ in den Vorrat'),
        content: SizedBox(
          width: 360,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Neue Packung mit ${Fmt.num_(i.targetSizeG, decimals: 0)} g als „Vorrat“ anlegen.'),
            const SizedBox(height: 12),
            NumberField(controller: price, label: 'Preis (optional)', suffix: '€'),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Abbrechen')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Übernehmen')),
        ],
      ),
    );
    final p = Fmt.parse(price.text);
    price.dispose();
    if (ok != true) return;
    try {
      await ref.read(repositoryProvider).shoppingItemToStock(i, priceEur: p);
      showMessage(m, '„${i.coffeeName}“ als Vorrat angelegt');
    } catch (e) {
      showMessage(m, 'Fehler: $e');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(shoppingProvider);
    final repo = ref.read(repositoryProvider);
    return _SectionCard(
      icon: Icons.shopping_cart_outlined,
      title: 'Einkaufsliste',
      subtitle: 'Zum Nachbestellen markierte Kaffees',
      child: AsyncBody(
        value: async,
        builder: (items) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Die Einkaufsliste ist leer. Aufgebrauchte Packungen lassen sich im Regal mit „Nachbestellen“ hinzufügen.',
                  style: TextStyle(color: KColors.muted)),
            ),
          for (final (idx, i) in items.indexed)
            Container(
              color: idx.isOdd ? const Color(0xFFF8F3EC) : null,
              child: Row(children: [
                Checkbox(value: i.isChecked, onChanged: (_) => repo.toggleShoppingItem(i)),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(i.coffeeName,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          decoration: i.isChecked ? TextDecoration.lineThrough : null,
                          color: i.isChecked ? KColors.muted : KColors.text,
                        )),
                    Text([if (i.roasterName.isNotEmpty) i.roasterName, '${Fmt.num_(i.targetSizeG, decimals: 0)} g'].join(' · '),
                        style: const TextStyle(fontSize: 12.5, color: KColors.muted)),
                  ]),
                ),
                IconButton(
                  tooltip: 'Als neuen Bestand übernehmen',
                  onPressed: () => _toStock(context, ref, i),
                  icon: const Icon(Icons.move_to_inbox_outlined, color: KColors.copper),
                ),
                IconButton(tooltip: 'Löschen', onPressed: () => repo.deleteShoppingItem(i), icon: const Icon(Icons.delete_outline)),
              ]),
            ),
          const SizedBox(height: 10),
          OutlinedButton.icon(onPressed: () => _add(context, ref), icon: const Icon(Icons.add), label: const Text('Eintrag hinzufügen')),
        ]),
      ),
    );
  }
}

// ------------------------------------------------------------ Equipment

class _EquipmentCard extends ConsumerStatefulWidget {
  const _EquipmentCard();

  @override
  ConsumerState<_EquipmentCard> createState() => _EquipmentCardState();
}

class _EquipmentCardState extends ConsumerState<_EquipmentCard> {
  late final AppSettings _s = ref.read(settingsProvider);
  late final _grinder = TextEditingController(text: _s.defaultGrinder);
  late final _dose = TextEditingController(text: Fmt.num_(_s.defaultDoseG));
  late final _temp = TextEditingController(text: Fmt.num_(_s.defaultTempC));
  late final _ratio = TextEditingController(text: Fmt.num_(_s.defaultRatio));
  late final _server = TextEditingController(text: _s.serverUrl);
  late final _api = TextEditingController(text: _s.externalApiUrl);
  late final _tiles = TextEditingController(text: _s.tileUrl);
  late BrewMethod _method = _s.defaultMethod;

  @override
  void dispose() {
    for (final c in [_grinder, _dose, _temp, _ratio, _server, _api, _tiles]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final m = ScaffoldMessenger.of(context);
    final cur = ref.read(settingsProvider);
    await ref.read(settingsProvider.notifier).update(cur.copyWith(
          defaultGrinder: _grinder.text,
          defaultMethod: _method,
          defaultDoseG: Fmt.parse(_dose.text) ?? cur.defaultDoseG,
          defaultTempC: Fmt.parse(_temp.text) ?? cur.defaultTempC,
          defaultRatio: Fmt.parse(_ratio.text) ?? cur.defaultRatio,
          serverUrl: _server.text,
          externalApiUrl: _api.text,
          tileUrl: _tiles.text,
        ));
    showMessage(m, 'Einstellungen gespeichert (nur auf diesem Gerät)');
  }

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      icon: Icons.tune,
      title: 'Equipment & Quellen',
      subtitle: 'Standardwerte für neue Brühungen',
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(controller: _grinder, decoration: const InputDecoration(labelText: 'Standard-Mühle', hintText: 'z. B. Comandante C40')),
        const SizedBox(height: 12),
        DropdownButtonFormField<BrewMethod>(
          borderRadius: KRadius.surfaceBr,
          initialValue: _method,
          decoration: const InputDecoration(labelText: 'Standard-Methode'),
          items: [
            for (final m in BrewMethod.values)
              DropdownMenuItem(value: m, child: Row(children: [MethodIcon(m, size: 20), const SizedBox(width: 8), Text(m.label)])),
          ],
          onChanged: (v) => setState(() => _method = v!),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: NumberField(controller: _dose, label: 'Dosis', suffix: 'g')),
          const SizedBox(width: 10),
          Expanded(child: NumberField(controller: _ratio, label: 'Ratio 1:')),
          const SizedBox(width: 10),
          Expanded(child: NumberField(controller: _temp, label: 'Temp.', suffix: '°C')),
        ]),
        const SizedBox(height: 20),
        const FormSection('Datenquellen'),
        TextField(
          controller: _server,
          decoration: InputDecoration(
            labelText: 'PocketBase-URL',
            hintText: 'leer = ${Uri.base.origin}',
            helperText: 'Leer lassen, wenn App und Backend über denselben Nginx laufen.',
            helperMaxLines: 2,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _api,
          decoration: const InputDecoration(
            labelText: 'Externe Kaffee-API (optional)',
            hintText: 'https://…/coffees?search={q}',
            helperText: '{q} = Suchbegriff. Ohne URL wird die lokale Liste genutzt.',
            helperMaxLines: 2,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _tiles,
          decoration: const InputDecoration(labelText: 'Karten-Kacheln', helperText: 'Standard: OpenStreetMap'),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save_outlined), label: const Text('Speichern')),
      ]),
    );
  }
}

// ------------------------------------------------------------ Export

class _DataCard extends ConsumerWidget {
  const _DataCard();

  Future<void> _export(BuildContext context, WidgetRef ref, String kind) async {
    final m = ScaffoldMessenger.of(context);
    final repo = ref.read(repositoryProvider);
    final stamp = DateFormat('yyyy-MM-dd').format(DateTime.now());
    try {
      // Immer frisch vom Server laden – die Listen-Streams sind beim direkten
      // Aufruf der Einstellungen evtl. noch nicht geladen.
      final (coffees, brews, recipes) = await (repo.fetchCoffees(), repo.fetchBrews(), repo.fetchRecipes()).wait;
      switch (kind) {
        case 'json':
          await downloadText(
            'brewlist-backup-$stamp.json',
            ExportBuilder.json(
              coffees: coffees,
              brews: brews,
              recipes: recipes,
              roasters: await repo.fetchRoasters(),
              shopping: await repo.fetchShopping(),
              appVersion: appVersion,
            ),
            mime: 'application/json',
          );
        case 'brews':
          await downloadText('brewlist-bruehungen-$stamp.csv',
              ExportBuilder.brewsCsv(brews, {for (final c in coffees) c.id: c}, {for (final r in recipes) r.id: r}),
              mime: 'text/csv');
        case 'coffees':
          await downloadText('brewlist-kaffees-$stamp.csv', ExportBuilder.coffeesCsv(coffees), mime: 'text/csv');
      }
    } catch (e) {
      showMessage(m, 'Export fehlgeschlagen: $e');
    }
  }

  Future<void> _presets(BuildContext context, WidgetRef ref) async {
    final m = ScaffoldMessenger.of(context);
    try {
      final repo = ref.read(repositoryProvider);
      final n = await restorePresetRecipes(repo, await repo.fetchRecipes());
      showMessage(m, n == 0 ? 'Alle Preset-Rezepte sind vorhanden' : '$n Preset-Rezepte wiederhergestellt');
    } catch (e) {
      showMessage(m, 'Fehler: $e');
    }
  }

  Future<void> _demo(BuildContext context, WidgetRef ref) async {
    final m = ScaffoldMessenger.of(context);
    final ok = await confirm(context,
        title: 'Demo-Daten laden?',
        message: 'Legt 6 Beispiel-Kaffees und 40 Brühungen an. Sie lassen sich danach einzeln löschen.',
        ok: 'Laden');
    if (!ok) return;
    showMessage(m, 'Demo-Daten werden angelegt…');
    try {
      final repo = ref.read(repositoryProvider);
      await loadDemoData(repo, await repo.fetchRecipes());
      showMessage(m, 'Demo-Daten angelegt');
    } catch (e) {
      showMessage(m, 'Fehler: $e');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => _SectionCard(
        icon: Icons.download_outlined,
        title: 'Daten-Export',
        subtitle: 'Backup und Tabellen für Excel/Calc',
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          FilledButton.icon(
            onPressed: () => _export(context, ref, 'json'),
            icon: const Icon(Icons.data_object),
            label: const Text('Komplett-Backup (.json)'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _export(context, ref, 'brews'),
            icon: const Icon(Icons.table_view_outlined),
            label: const Text('Brühungen (.csv)'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _export(context, ref, 'coffees'),
            icon: const Icon(Icons.table_view_outlined),
            label: const Text('Kaffees (.csv)'),
          ),
          const SizedBox(height: 6),
          const Text('CSV: UTF-8 mit BOM, Semikolon und Dezimalkomma – öffnet direkt in Excel.',
              style: TextStyle(fontSize: 12, color: KColors.muted)),
          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider()),
          OutlinedButton.icon(
            onPressed: () => _presets(context, ref),
            icon: const Icon(Icons.restore),
            label: const Text('Preset-Rezepte wiederherstellen'),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => _demo(context, ref),
            icon: const Icon(Icons.science_outlined),
            label: const Text('Demo-Daten laden'),
          ),
        ]),
      );
}

// ------------------------------------------------------------ System

class _SystemCard extends ConsumerWidget {
  const _SystemCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(serverHealthProvider);
    final bt = ref.watch(scaleServiceProvider).isSupported;
    Widget row(String label, Widget value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [Expanded(child: Text(label)), value]),
        );
    Widget status(bool ok, String text) => Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: ok ? KColors.positive : KColors.negative, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
        ]);

    return _SectionCard(
      icon: Icons.monitor_heart_outlined,
      title: 'System-Status',
      subtitle: ref.watch(serverUrlProvider),
      child: Column(children: [
        row(
          'PocketBase',
          health.when(
            data: (ok) => status(ok, ok ? 'Verbunden' : 'Nicht erreichbar'),
            loading: () => const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            error: (_, _) => status(false, 'Fehler'),
          ),
        ),
        row('Web Bluetooth (Waage)', status(bt, bt ? 'Verfügbar' : 'Nicht verfügbar')),
        row('App-Version', const Text(appVersion, style: TextStyle(fontWeight: FontWeight.w600, fontFeatures: tabular))),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => ref.invalidate(serverHealthProvider),
            icon: const Icon(Icons.refresh),
            label: const Text('Erneut prüfen'),
          ),
        ),
      ]),
    );
  }
}
