import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models/equipment.dart';
import '../../data/repository.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets.dart';

Future<void> _run(BuildContext context, Future<void> Function() f, String done) async {
  final m = ScaffoldMessenger.of(context);
  final l = context.l10n;
  try {
    await f();
    if (done.isNotEmpty) showMessage(m, done);
  } catch (e) {
    showMessage(m, l.commonError('$e'));
  }
}

/// Geräte und ihre Wartung (`/settings/equipment`).
class EquipmentScreen extends ConsumerWidget {
  const EquipmentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.equipmentTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: () => showDialog<void>(context: context, builder: (_) => const _EquipmentDialog()),
              icon: const Icon(Icons.add),
              label: Text(l.equipmentAdd),
            ),
          ),
        ],
      ),
      body: AsyncBody(
        value: ref.watch(equipmentProvider),
        builder: (items) => items.isEmpty
            ? EmptyState(title: l.equipmentEmpty, message: l.equipmentEmptyMessage)
            : ListView(padding: const EdgeInsets.all(20), children: [
                for (final e in items)
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Padding(padding: const EdgeInsets.only(bottom: 14), child: _EquipmentPanel(equipment: e)),
                    ),
                  ),
              ]),
      ),
    );
  }
}

class _EquipmentPanel extends ConsumerWidget {
  const _EquipmentPanel({required this.equipment});
  final Equipment equipment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final repo = ref.read(repositoryProvider);
    final states = ref.watch(maintenanceProvider).where((s) => s.equipment.id == equipment.id).toList();
    final uses = (ref.watch(brewsProvider).value ?? const []).where(equipment.usedIn).length;
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(equipment.type.icon, color: KColors.copper),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(equipment.name, style: Theme.of(context).textTheme.titleMedium),
              Text(
                [equipment.type.label, l.equipmentUses(uses)].join(' · '),
                style: TextStyle(fontSize: 12.5, color: KColors.muted),
              ),
            ]),
          ),
          IconButton(
            tooltip: l.commonEdit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => showDialog<void>(context: context, builder: (_) => _EquipmentDialog(initial: equipment)),
          ),
          IconButton(
            tooltip: l.commonDelete,
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              if (!await confirm(context, title: l.equipmentDeleteTitle(equipment.name), message: l.equipmentDeleteMessage)) return;
              if (context.mounted) await _run(context, () => repo.deleteEquipment(equipment), l.equipmentDeleted);
            },
          ),
        ]),
        if (equipment.notes.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(equipment.notes)),
        const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider()),
        for (final s in states) _TaskRow(state: s),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => showDialog<void>(context: context, builder: (_) => _TaskDialog(equipment: equipment)),
            icon: const Icon(Icons.add_alarm, size: 18),
            label: Text(l.equipmentTaskAdd),
          ),
        ),
      ]),
    );
  }
}

class _TaskRow extends ConsumerWidget {
  const _TaskRow({required this.state});
  final MaintenanceState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = state.task;
    final repo = ref.read(repositoryProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Icon(state.isDue ? Icons.notification_important_outlined : Icons.check_circle_outline,
            size: 20, color: state.isDue ? KColors.warning : KColors.positive),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.title, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(
              [state.label, if (t.lastDoneAt != null) l.equipmentLastDone(Fmt.date(t.lastDoneAt))].join(' · '),
              style: TextStyle(fontSize: 12.5, color: state.isDue ? KColors.text : KColors.muted),
            ),
          ]),
        ),
        TextButton(
          onPressed: () => _run(context, () => repo.completeTask(t), l.equipmentTaskDone(t.title)),
          child: Text(l.equipmentMarkDone),
        ),
        PopupMenuButton<String>(
          tooltip: l.equipmentTaskMenu,
          onSelected: (v) {
            if (v == 'edit') showDialog<void>(context: context, builder: (_) => _TaskDialog(equipment: state.equipment, initial: t));
            if (v == 'delete') _run(context, () => repo.deleteTask(t), '');
          },
          itemBuilder: (_) => [
            PopupMenuItem(value: 'edit', child: ListTile(leading: const Icon(Icons.edit_outlined), title: Text(l.commonEdit))),
            PopupMenuItem(value: 'delete', child: ListTile(leading: const Icon(Icons.delete_outline), title: Text(l.commonDelete))),
          ],
        ),
      ]),
    );
  }
}

class _EquipmentDialog extends ConsumerStatefulWidget {
  const _EquipmentDialog({this.initial});
  final Equipment? initial;

  @override
  ConsumerState<_EquipmentDialog> createState() => _EquipmentDialogState();
}

class _EquipmentDialogState extends ConsumerState<_EquipmentDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _notes = TextEditingController(text: widget.initial?.notes);
  late EquipmentType _type = widget.initial?.type ?? EquipmentType.grinder;
  bool _withTasks = true;

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final nav = Navigator.of(context);
    final repo = ref.read(repositoryProvider);
    final isNew = widget.initial == null;
    await _run(context, () async {
      final saved = await repo.saveEquipment(
        Equipment(id: widget.initial?.id ?? '', name: _name.text.trim(), type: _type, notes: _notes.text.trim()),
      );
      if (isNew && _withTasks) {
        for (final (title, days) in _type.suggestedTasks) {
          await repo.saveTask(MaintenanceTask(equipmentId: saved.id, title: title, intervalDays: days));
        }
      }
      nav.pop();
    }, '');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final suggested = _type.suggestedTasks;
    return AlertDialog(
      title: Text(widget.initial == null ? l.equipmentAdd : l.commonEdit),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SizedBox(height: 6),
              DropdownButtonFormField<EquipmentType>(
                borderRadius: KRadius.surfaceBr,
                initialValue: _type,
                decoration: InputDecoration(labelText: l.equipmentType),
                items: [
                  for (final t in EquipmentType.values)
                    DropdownMenuItem(value: t, child: Row(children: [Icon(t.icon, size: 20), const SizedBox(width: 8), Text(t.label)])),
                ],
                onChanged: (v) => setState(() => _type = v!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _name,
                autofocus: true,
                decoration: InputDecoration(labelText: l.equipmentName),
                validator: (v) => (v ?? '').trim().isEmpty ? l.equipmentNameRequired : null,
              ),
              const SizedBox(height: 12),
              TextFormField(controller: _notes, minLines: 1, maxLines: 4, decoration: InputDecoration(labelText: l.equipmentNotes)),
              if (widget.initial == null && suggested.isNotEmpty)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _withTasks,
                  onChanged: (v) => setState(() => _withTasks = v ?? true),
                  title: Text(l.equipmentSuggestTasks),
                  subtitle: Text([for (final (title, days) in suggested) l.equipmentEveryDays(title, '$days')].join(', ')),
                ),
            ]),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.commonCancel)),
        FilledButton(onPressed: _save, child: Text(l.commonSave)),
      ],
    );
  }
}

class _TaskDialog extends ConsumerStatefulWidget {
  const _TaskDialog({required this.equipment, this.initial});
  final Equipment equipment;
  final MaintenanceTask? initial;

  @override
  ConsumerState<_TaskDialog> createState() => _TaskDialogState();
}

class _TaskDialogState extends ConsumerState<_TaskDialog> {
  final _formKey = GlobalKey<FormState>();
  static String _text(int? v) => (v ?? 0) == 0 ? '' : '$v';
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _days = TextEditingController(text: _text(widget.initial?.intervalDays));
  late final _brews = TextEditingController(text: _text(widget.initial?.intervalBrews));

  @override
  void dispose() {
    for (final c in [_title, _days, _brews]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final nav = Navigator.of(context);
    await _run(context, () async {
      await ref.read(repositoryProvider).saveTask(MaintenanceTask(
            id: widget.initial?.id ?? '',
            equipmentId: widget.equipment.id,
            title: _title.text.trim(),
            intervalDays: int.tryParse(_days.text.trim()) ?? 0,
            intervalBrews: int.tryParse(_brews.text.trim()) ?? 0,
          ));
      nav.pop();
    }, '');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    String? number(String? v) {
      final t = (v ?? '').trim();
      return t.isEmpty || (int.tryParse(t) ?? 0) > 0 ? null : l.equipmentIntervalInvalid;
    }

    return AlertDialog(
      title: Text(widget.initial == null ? l.equipmentTaskAdd : l.commonEdit),
      content: SizedBox(
        width: 380,
        child: Form(
          key: _formKey,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SizedBox(height: 6),
            TextFormField(
              controller: _title,
              autofocus: true,
              decoration: InputDecoration(labelText: l.equipmentTaskTitle, hintText: l.equipmentTaskDescale),
              validator: (v) => (v ?? '').trim().isEmpty ? l.equipmentNameRequired : null,
            ),
            const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: TextFormField(
                  controller: _days,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l.equipmentIntervalDays),
                  validator: (v) => number(v) ?? (v!.trim().isEmpty && _brews.text.trim().isEmpty ? l.equipmentIntervalRequired : null),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _brews,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l.equipmentIntervalBrews),
                  validator: number,
                ),
              ),
            ]),
            const SizedBox(height: 8),
            Text(l.equipmentIntervalHelper, style: TextStyle(fontSize: 12.5, color: KColors.muted)),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.commonCancel)),
        FilledButton(onPressed: _save, child: Text(l.commonSave)),
      ],
    );
  }
}

/// Hinweis auf fällige Wartung (Brüh-Assistent, Einstellungen).
class MaintenanceHint extends ConsumerWidget {
  const MaintenanceHint({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final due = ref.watch(maintenanceProvider).where((s) => s.isDue).toList();
    if (due.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: KColors.copperTint,
        borderRadius: KRadius.controlBr,
        child: InkWell(
          borderRadius: KRadius.controlBr,
          onTap: () => context.go('/settings/equipment'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(children: [
              Icon(Icons.notification_important_outlined, size: 18, color: KColors.copper),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.l10n.equipmentHint(due.map((s) => '${s.equipment.name} (${s.task.title})').join(', ')),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
              const Icon(Icons.chevron_right, size: 18),
            ]),
          ),
        ),
      ),
    );
  }
}
