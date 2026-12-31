import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketbase/pocketbase.dart';

import '../../core/brew_math.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/recipe_share.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets.dart';

/// Rezepte aus Link, Text oder Datei übernehmen – immer mit Vorschau.
class RecipeImportDialog extends ConsumerStatefulWidget {
  const RecipeImportDialog({super.key, this.payload});

  /// Inhalt eines geöffneten Teilen-Links.
  final String? payload;

  @override
  ConsumerState<RecipeImportDialog> createState() => _RecipeImportDialogState();
}

class _RecipeImportDialogState extends ConsumerState<RecipeImportDialog> {
  final _input = TextEditingController();
  String _text = '';
  List<ImportedRecipe>? _found;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.payload case final p?) _preview(() async => RecipeLink.decode(p));
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _preview(Future<String?> Function() read) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final text = await read();
      if (text != null) {
        final found = await ref.read(recipeShareProvider).import(text, preview: true);
        _text = text;
        _found = found;
      }
    } catch (e) {
      _error = _message(e);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _save() async {
    final m = ScaffoldMessenger.of(context);
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      final saved = await ref.read(recipeShareProvider).import(_text, preview: false);
      showMessage(m, l.importDone(saved.length));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = _message(e);
        });
      }
    }
  }

  // Nur 400 und kaputte Dateien heißen „kein Rezept“, alles andere ist ein echter Fehler.
  String _message(Object e) =>
      e is ClientException && e.statusCode != 400 ? l10n.commonError('$e') : l10n.importNothingFound;

  Future<String?> _pick() async {
    final file = (await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json', 'jsonld', 'html', 'htm', 'zip'],
    )).firstOrNull;
    return file == null ? null : recipeTextFromFile(await file.readAsBytes());
  }

  String _warning(String code) => switch (code) {
        'no_dose' => l10n.importWarnDose,
        'no_water' => l10n.importWarnWater,
        'guessed_times' => l10n.importWarnTimes,
        'no_method' => l10n.importWarnMethod,
        _ => code,
      };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final found = _found;
    return AlertDialog(
      scrollable: true,
      title: Text(l.importTitle),
      content: SizedBox(
        width: 480,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (found == null) ...[
            Text(l.importHint),
            const SizedBox(height: 12),
            TextField(
              controller: _input,
              minLines: 4,
              maxLines: 8,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.importPaste, alignLabelWithHint: true),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _preview(_pick),
              icon: const Icon(Icons.upload_file_outlined),
              label: Text(l.importChooseFile),
            ),
          ] else
            for (final f in found) _FoundRecipe(f, warnings: [for (final w in f.warnings) _warning(w)]),
          if (_busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
          if (_error case final e?)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(e, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.commonCancel)),
        if (found == null)
          FilledButton(
            onPressed: _busy || _input.text.trim().isEmpty ? null : () => _preview(() async => RecipeLink.unwrap(_input.text)),
            child: Text(l.importPreview),
          )
        else
          FilledButton(onPressed: _busy ? null : _save, child: Text(l.importSave(found.length))),
      ],
    );
  }
}

class _FoundRecipe extends StatelessWidget {
  const _FoundRecipe(this.item, {required this.warnings});
  final ImportedRecipe item;
  final List<String> warnings;

  @override
  Widget build(BuildContext context) {
    final r = item.recipe;
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        MethodIcon(r.method, size: 30),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.name, style: t.titleMedium),
            Text(
              '${r.method.label} · ${Fmt.num_(r.defaultDoseG)} g · ${BrewMath.ratioLabel(r.defaultRatio)} · ${Fmt.temp(r.waterTempC)} · '
              '${Fmt.duration(r.totalDurationSec)} min · ${context.l10n.recipesPhaseCount(r.phases.length)}',
              style: t.bodySmall?.copyWith(fontFeatures: tabular),
            ),
            for (final w in warnings)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.info_outline, size: 16, color: KColors.copper),
                  const SizedBox(width: 6),
                  Expanded(child: Text(w, style: t.bodySmall)),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }
}
