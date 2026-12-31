import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/auth.dart';
import '../../data/backup_service.dart';
import '../../data/export_service.dart';
import '../../data/models/enums.dart';
import '../../data/models/shopping_item.dart';
import '../../data/pb_client.dart';
import '../../data/repository.dart';
import '../../data/scale/scale_service.dart';
import '../../data/settings_store.dart';
import '../../data/settings_sync.dart';
import '../../l10n/l10n.dart';
import '../../shared/form_fields.dart';
import '../../shared/responsive_scaffold.dart';
import '../../shared/widgets.dart';
import '../equipment/equipment_screen.dart';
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
    const language = _LanguageCard();

    return Scaffold(
      body: PageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(
              title: context.l10n.settingsTitle,
              trailingIcon: Icon(Icons.settings, color: KColors.copper, size: 22),
            ),
            Expanded(
              child: width >= 1150
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(child: SingleChildScrollView(child: shopping)),
                        const SizedBox(width: 16),
                        const Expanded(child: SingleChildScrollView(child: equipment)),
                        const SizedBox(width: 16),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              children: const [language, SizedBox(height: 16), data, SizedBox(height: 16), system],
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView(
                      padding: const EdgeInsets.only(bottom: 24),
                      children: const [
                        shopping,
                        SizedBox(height: 16),
                        equipment,
                        SizedBox(height: 16),
                        language,
                        SizedBox(height: 16),
                        data,
                        SizedBox(height: 16),
                        system,
                      ],
                    ),
            ),
          ],
        ),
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
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: KColors.copperTint, borderRadius: KRadius.controlBr),
              child: Icon(icon, color: KColors.copper, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  Text(subtitle, style: TextStyle(fontSize: 13, color: KColors.muted)),
                ],
              ),
            ),
          ],
        ),
        const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider()),
        child,
      ],
    ),
  );
}

// ------------------------------------------------------------ Einkaufsliste

class _ShoppingCard extends ConsumerWidget {
  const _ShoppingCard();

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final name = TextEditingController();
    final roaster = TextEditingController();
    final size = TextEditingController(text: '250');
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.settingsShoppingAddTitle),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                autofocus: true,
                decoration: InputDecoration(labelText: l.settingsShoppingCoffeeLabel),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: roaster,
                decoration: InputDecoration(labelText: l.settingsShoppingRoasterLabel),
              ),
              const SizedBox(height: 10),
              NumberField(controller: size, label: l.settingsShoppingBagSizeLabel, suffix: 'g'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.commonAdd)),
        ],
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty) {
      await ref
          .read(repositoryProvider)
          .saveShoppingItem(
            ShoppingItem(
              coffeeName: name.text.trim(),
              roasterName: roaster.text.trim(),
              targetSizeG: Fmt.parse(size.text) ?? 250,
            ),
          );
    }
    name.dispose();
    roaster.dispose();
    size.dispose();
  }

  Future<void> _toStock(BuildContext context, WidgetRef ref, ShoppingItem i) async {
    final m = ScaffoldMessenger.of(context);
    final l = context.l10n;
    final price = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.settingsToStockTitle(i.coffeeName)),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.settingsToStockMessage(Fmt.num_(i.targetSizeG, decimals: 0))),
              const SizedBox(height: 12),
              NumberField(controller: price, label: l.settingsToStockPriceLabel, suffix: '€'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.settingsToStockConfirm)),
        ],
      ),
    );
    final p = Fmt.parse(price.text);
    price.dispose();
    if (ok != true) return;
    try {
      await ref.read(repositoryProvider).shoppingItemToStock(i, priceEur: p);
      showMessage(m, l.settingsToStockDone(i.coffeeName));
    } catch (e) {
      showMessage(m, l.commonError('$e'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(shoppingProvider);
    final repo = ref.read(repositoryProvider);
    final l = context.l10n;
    return _SectionCard(
      icon: Icons.shopping_cart_outlined,
      title: l.settingsShoppingTitle,
      subtitle: l.settingsShoppingSubtitle,
      child: AsyncBody(
        value: async,
        builder: (items) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(l.settingsShoppingEmpty, style: TextStyle(color: KColors.muted)),
              ),
            for (final (idx, i) in items.indexed)
              Container(
                color: idx.isOdd ? KColors.zebra : null,
                child: Row(
                  children: [
                    Checkbox(value: i.isChecked, onChanged: (_) => repo.toggleShoppingItem(i)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            i.coffeeName,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              decoration: i.isChecked ? TextDecoration.lineThrough : null,
                              color: i.isChecked ? KColors.muted : KColors.text,
                            ),
                          ),
                          Text(
                            [
                              if (i.roasterName.isNotEmpty) i.roasterName,
                              '${Fmt.num_(i.targetSizeG, decimals: 0)} g',
                            ].join(' · '),
                            style: TextStyle(fontSize: 12.5, color: KColors.muted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l.settingsShoppingToStockTooltip,
                      onPressed: () => _toStock(context, ref, i),
                      icon: Icon(Icons.move_to_inbox_outlined, color: KColors.copper),
                    ),
                    IconButton(
                      tooltip: l.commonDelete,
                      onPressed: () => repo.deleteShoppingItem(i),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _add(context, ref),
              icon: const Icon(Icons.add),
              label: Text(l.settingsShoppingAddButton),
            ),
          ],
        ),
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
    final l = context.l10n;
    final cur = ref.read(settingsProvider);
    final next = cur.copyWith(
      defaultGrinder: _grinder.text,
      defaultMethod: _method,
      defaultDoseG: Fmt.parse(_dose.text) ?? cur.defaultDoseG,
      defaultTempC: Fmt.parse(_temp.text) ?? cur.defaultTempC,
      defaultRatio: Fmt.parse(_ratio.text) ?? cur.defaultRatio,
      serverUrl: _server.text,
      externalApiUrl: _api.text,
      tileUrl: _tiles.text.trim().isEmpty ? AppSettings.defaultTileUrl : _tiles.text,
    );
    // Neue Server-Adresse: Dort gelten die Einstellungen des anderen Servers.
    if (next.serverUrl.trim() != cur.serverUrl.trim()) {
      await ref.read(settingsProvider.notifier).update(next);
      showMessage(m, l.settingsSaved);
      return;
    }
    try {
      await ref.read(settingsSyncProvider).save(next);
      showMessage(m, l.settingsSaved);
    } catch (_) {
      showMessage(m, l.settingsSavedLocally);
    }
  }

  /// Änderungen eines anderen Geräts in unveränderte Felder übernehmen.
  void _refill(AppSettings? old, AppSettings s) {
    if (old == null || old.sameShared(s)) return;
    void set(TextEditingController c, String before, String after) {
      if (c.text == before) c.text = after;
    }

    set(_grinder, old.defaultGrinder, s.defaultGrinder);
    set(_dose, Fmt.num_(old.defaultDoseG), Fmt.num_(s.defaultDoseG));
    set(_temp, Fmt.num_(old.defaultTempC), Fmt.num_(s.defaultTempC));
    set(_ratio, Fmt.num_(old.defaultRatio), Fmt.num_(s.defaultRatio));
    set(_api, old.externalApiUrl, s.externalApiUrl);
    set(_tiles, old.tileUrl, s.tileUrl);
    if (_method == old.defaultMethod) setState(() => _method = s.defaultMethod);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    ref.listen(settingsProvider, _refill);
    return _SectionCard(
      icon: Icons.tune,
      title: l.settingsEquipmentTitle,
      subtitle: l.settingsEquipmentSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const MaintenanceHint(),
          OutlinedButton.icon(
            onPressed: () => context.go('/settings/equipment'),
            icon: const Icon(Icons.build_outlined),
            label: Text(l.equipmentManage),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _grinder,
            decoration: InputDecoration(labelText: l.settingsDefaultGrinder, hintText: l.settingsDefaultGrinderHint),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<BrewMethod>(
            key: ValueKey(_method),
            borderRadius: KRadius.surfaceBr,
            initialValue: _method,
            decoration: InputDecoration(labelText: l.settingsDefaultMethod),
            items: [
              for (final m in BrewMethod.values)
                DropdownMenuItem(
                  value: m,
                  child: Row(children: [MethodIcon(m, size: 20), const SizedBox(width: 8), Text(m.label)]),
                ),
            ],
            onChanged: (v) => setState(() => _method = v!),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: NumberField(controller: _dose, label: l.settingsDose, suffix: 'g'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NumberField(controller: _ratio, label: l.settingsRatio),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NumberField(controller: _temp, label: l.settingsTemp, suffix: '°C'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          FormSection(l.settingsDataSources),
          TextField(
            controller: _server,
            decoration: InputDecoration(
              labelText: l.settingsServerUrl,
              hintText: l.settingsServerUrlHint(Uri.base.origin),
              helperText: l.settingsServerUrlHelper,
              helperMaxLines: 2,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _api,
            decoration: InputDecoration(
              labelText: l.settingsExternalApi,
              hintText: l.settingsExternalApiHint('{q}'),
              helperText: l.settingsExternalApiHelper('{q}'),
              helperMaxLines: 2,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _tiles,
            decoration: InputDecoration(labelText: l.settingsTiles, helperText: l.settingsTilesHelper),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save_outlined), label: Text(l.commonSave)),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ Sprache

class _LanguageCard extends ConsumerWidget {
  const _LanguageCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final (language, themeMode) = ref.watch(settingsProvider.select((s) => (s.language, s.themeMode)));
    final dispatcher = WidgetsBinding.instance.platformDispatcher;
    final system = resolveAppLocale('system', dispatcher.locale);
    final systemDark = dispatcher.platformBrightness == Brightness.dark;
    // Sprachnamen immer in der jeweiligen Sprache selbst.
    String name(String code) => code == 'de' ? 'Deutsch' : 'English';
    void save(AppSettings Function(AppSettings) change) {
      ref.read(settingsProvider.notifier).update(change(ref.read(settingsProvider)));
    }

    final mode = const ['system', 'light', 'dark'].contains(themeMode) ? themeMode : 'system';
    return _SectionCard(
      icon: Icons.translate,
      title: l.settingsLanguageTitle,
      subtitle: l.settingsLanguageSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            borderRadius: KRadius.surfaceBr,
            initialValue: const ['system', 'de', 'en'].contains(language) ? language : 'system',
            decoration: InputDecoration(labelText: l.settingsLanguageLabel),
            items: [
              DropdownMenuItem(value: 'system', child: Text(l.settingsLanguageSystem(name(system.languageCode)))),
              DropdownMenuItem(value: 'de', child: Text(name('de'))),
              DropdownMenuItem(value: 'en', child: Text(name('en'))),
            ],
            onChanged: (v) {
              if (v == null || v == language) return;
              save((s) => s.copyWith(language: v));
            },
          ),
          const SizedBox(height: 16),
          Text(l.settingsAppearanceLabel, style: TextStyle(fontSize: 13, color: KColors.muted)),
          const SizedBox(height: 6),
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: 'system',
                                label: Text(l.settingsAppearanceSystem),
              ),
              ButtonSegment(
                value: 'light',
                                label: Text(l.settingsAppearanceLight),
              ),
              ButtonSegment(
                value: 'dark',
                                label: Text(l.settingsAppearanceDark),
              ),
            ],
            selected: {mode},
            onSelectionChanged: (v) => save((s) => s.copyWith(themeMode: v.first)),
          ),
          if (mode == 'system')
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l.settingsAppearanceSystemHint(systemDark ? l.settingsAppearanceDark : l.settingsAppearanceLight),
                style: TextStyle(fontSize: 12, color: KColors.muted),
              ),
            ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ Export

class _DataCard extends ConsumerWidget {
  const _DataCard();

  Future<void> _export(BuildContext context, WidgetRef ref, String kind) async {
    final m = ScaffoldMessenger.of(context);
    final l = context.l10n;
    final repo = ref.read(repositoryProvider);
    final stamp = DateFormat('yyyy-MM-dd').format(DateTime.now());
    try {
      // Immer frisch vom Server laden – die Listen-Streams sind beim direkten
      // Aufruf der Einstellungen evtl. noch nicht geladen.
      final (coffees, brews, recipes) = await (repo.fetchCoffees(), repo.fetchBrews(), repo.fetchRecipes()).wait;
      switch (kind) {
        case 'brews':
          await downloadText(
            'brewlist-${l.settingsExportFileBrews}-$stamp.csv',
            ExportBuilder.brewsCsv(brews, {for (final c in coffees) c.id: c}, {for (final r in recipes) r.id: r}),
            mime: 'text/csv',
          );
        case 'coffees':
          await downloadText(
            'brewlist-${l.settingsExportFileCoffees}-$stamp.csv',
            ExportBuilder.coffeesCsv(coffees),
            mime: 'text/csv',
          );
      }
    } catch (e) {
      showMessage(m, l.settingsExportFailed('$e'));
    }
  }

  Future<void> _backup(BuildContext context, WidgetRef ref) async {
    final m = ScaffoldMessenger.of(context);
    final l = context.l10n;
    final stamp = DateFormat('yyyy-MM-dd').format(DateTime.now());
    showMessage(m, l.settingsBackupCreating);
    try {
      final backup = await ref.read(backupServiceProvider).create();
      await downloadBytes('brewlist-backup-$stamp.zip', backup.toZip(), mime: 'application/zip');
      showMessage(m, l.settingsBackupCreated(backup.images.length));
    } catch (e) {
      showMessage(m, l.settingsExportFailed('$e'));
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final m = ScaffoldMessenger.of(context);
    final l = context.l10n;
    final file = (await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['zip', 'json'])).firstOrNull;
    if (file == null) return;
    final BackupContent backup;
    try {
      backup = BackupContent.parse(await file.readAsBytes());
    } catch (_) {
      showMessage(m, l.settingsRestoreInvalid);
      return;
    }
    if (!context.mounted) return;
    final replace = await showDialog<bool>(context: context, builder: (_) => _RestoreDialog(backup: backup));
    if (replace == null) return;
    showMessage(m, l.settingsRestoreRunning);
    try {
      final r = await ref.read(backupServiceProvider).restore(backup, replace: replace);
      showMessage(m, r.failedImages == 0 ? l.settingsRestoreDone(r.imported) : l.settingsRestoreImagesFailed('${r.imported}', '${r.failedImages}'));
    } catch (e) {
      showMessage(m, l.settingsRestoreFailed('$e'));
    }
  }

  Future<void> _presets(BuildContext context, WidgetRef ref) async {
    final m = ScaffoldMessenger.of(context);
    final l = context.l10n;
    try {
      final repo = ref.read(repositoryProvider);
      final n = await restorePresetRecipes(repo, await repo.fetchRecipes());
      showMessage(m, n == 0 ? l.settingsPresetsComplete : l.settingsPresetsRestored(n));
    } catch (e) {
      showMessage(m, l.commonError('$e'));
    }
  }

  Future<void> _demo(BuildContext context, WidgetRef ref) async {
    final m = ScaffoldMessenger.of(context);
    final l = context.l10n;
    final ok = await confirm(
      context,
      title: l.settingsDemoConfirmTitle,
      message: l.settingsDemoConfirmMessage,
      ok: l.settingsDemoConfirmOk,
    );
    if (!ok) return;
    showMessage(m, l.settingsDemoLoading);
    try {
      final repo = ref.read(repositoryProvider);
      await loadDemoData(repo, await repo.fetchRecipes());
      showMessage(m, l.settingsDemoDone);
    } catch (e) {
      showMessage(m, l.commonError('$e'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => _SectionCard(
    icon: Icons.download_outlined,
    title: context.l10n.settingsExportTitle,
    subtitle: context.l10n.settingsExportSubtitle,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: () => _backup(context, ref),
          icon: const Icon(Icons.archive_outlined),
          label: Text(context.l10n.settingsBackupCreate),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _restore(context, ref),
          icon: const Icon(Icons.settings_backup_restore),
          label: Text(context.l10n.settingsRestore),
        ),
        const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider()),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _export(context, ref, 'brews'),
          icon: const Icon(Icons.table_view_outlined),
          label: Text(context.l10n.settingsExportBrews),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _export(context, ref, 'coffees'),
          icon: const Icon(Icons.table_view_outlined),
          label: Text(context.l10n.settingsExportCoffees),
        ),
        const SizedBox(height: 6),
        Text(context.l10n.settingsExportCsvHint, style: TextStyle(fontSize: 12, color: KColors.muted)),
        const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider()),
        OutlinedButton.icon(
          onPressed: () => _presets(context, ref),
          icon: const Icon(Icons.restore),
          label: Text(context.l10n.settingsRestorePresets),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => _demo(context, ref),
          icon: const Icon(Icons.science_outlined),
          label: Text(context.l10n.settingsLoadDemo),
        ),
      ],
    ),
  );
}

/// Zeigt den Inhalt des Backups und fragt nach der Art des Einspielens.
/// Ergebnis: `true` = ersetzen, `false` = zusammenführen, `null` = Abbruch.
class _RestoreDialog extends StatefulWidget {
  const _RestoreDialog({required this.backup});
  final BackupContent backup;

  @override
  State<_RestoreDialog> createState() => _RestoreDialogState();
}

class _RestoreDialogState extends State<_RestoreDialog> {
  bool _replace = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final b = widget.backup;
    final date = DateTime.tryParse('${b.data['exported_at']}')?.toLocal();
    return AlertDialog(
      title: Text(l.settingsRestoreTitle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.settingsRestoreContent(
                date == null ? '–' : Fmt.dateTime(date),
                '${b.count('coffees')}',
                '${b.count('brews')}',
                '${b.count('recipes')}',
                '${b.images.length}',
              )),
              const SizedBox(height: 12),
              RadioGroup<bool>(
                groupValue: _replace,
                onChanged: (v) => setState(() => _replace = v ?? false),
                child: Column(children: [
                  RadioListTile(value: false, title: Text(l.settingsRestoreMerge), subtitle: Text(l.settingsRestoreMergeHint), contentPadding: EdgeInsets.zero),
                  RadioListTile(value: true, title: Text(l.settingsRestoreReplace), subtitle: Text(l.settingsRestoreReplaceHint), contentPadding: EdgeInsets.zero),
                ]),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.commonCancel)),
        FilledButton(onPressed: () => Navigator.pop(context, _replace), child: Text(l.settingsRestoreConfirm)),
      ],
    );
  }
}

// ------------------------------------------------------------ System

class _SystemCard extends ConsumerWidget {
  const _SystemCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(serverHealthProvider);
    final bt = ref.watch(scaleServiceProvider).isSupported;
    final l = context.l10n;
    Widget row(String label, Widget value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          value,
        ],
      ),
    );
    Widget status(bool ok, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: ok ? KColors.positive : KColors.negative, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );

    return _SectionCard(
      icon: Icons.monitor_heart_outlined,
      title: l.settingsSystemTitle,
      subtitle: ref.watch(serverUrlProvider),
      child: Column(
        children: [
          row(
            'PocketBase',
            health.when(
              data: (ok) => status(ok, ok ? l.settingsConnected : l.settingsUnreachable),
              loading: () => const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
              error: (_, _) => status(false, l.settingsStatusError),
            ),
          ),
          row(l.settingsBluetooth, status(bt, bt ? l.settingsAvailable : l.settingsUnavailable)),
          row(
            l.settingsAppVersion,
            const Text(
              appVersion,
              style: TextStyle(fontWeight: FontWeight.w600, fontFeatures: tabular),
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => ref.invalidate(serverHealthProvider),
              icon: const Icon(Icons.refresh),
              label: Text(l.settingsCheckAgain),
            ),
          ),
          if (ref.watch(accessProvider).value == Access.loggedIn)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => ref.read(accessProvider.notifier).logout(),
                icon: const Icon(Icons.logout),
                label: Text(l.loginLogout),
              ),
            ),
        ],
      ),
    );
  }
}
