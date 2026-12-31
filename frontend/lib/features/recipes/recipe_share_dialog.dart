import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme.dart';
import '../../data/export_service.dart';
import '../../data/models/recipe.dart';
import '../../data/pb_client.dart';
import '../../data/recipe_share.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets.dart';

/// Ein Rezept weitergeben: Link, QR-Code oder Datei.
class RecipeShareDialog extends ConsumerWidget {
  const RecipeShareDialog({super.key, required this.recipe});
  final Recipe recipe;

  String get _filename {
    final s = recipe.name.replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '-').replaceAll(RegExp(r'^-+|-+$'), '');
    return s.isEmpty ? 'recipe' : s;
  }

  Future<void> _file(BuildContext context, WidgetRef ref, String format) async {
    final m = ScaffoldMessenger.of(context);
    final l = context.l10n;
    try {
      final data = await ref.read(recipeShareProvider).export(recipe, format, l.localeName);
      if (format == 'tandoor') {
        await downloadBytes('$_filename-tandoor.zip', tandoorZip(data), mime: 'application/zip');
      } else {
        await downloadText('$_filename.$format.json', const JsonEncoder.withIndent('  ').convert(data),
            mime: 'application/json');
      }
    } catch (e) {
      showMessage(m, l.commonError('$e'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final link = RecipeLink.url(ref.watch(serverUrlProvider), recipe);
    Widget file(String format, IconData icon, String title, String hint) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(hint),
          trailing: const Icon(Icons.download_outlined),
          onTap: () => _file(context, ref, format),
        );
    return AlertDialog(
      scrollable: true,
      title: Text(l.shareTitle(recipe.name)),
      content: SizedBox(
        width: 420,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(
            // Immer dunkel auf weiß: Umgekehrte Codes lesen viele Kameras nicht.
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.white, borderRadius: KRadius.surfaceBr),
              child: QrImageView(
                data: link,
                size: 240,
                padding: EdgeInsets.zero,
                semanticsLabel: l.shareQr,
                errorStateBuilder: (_, _) => Center(child: Text(l.shareQrTooLong, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black))),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () async {
              final m = ScaffoldMessenger.of(context);
              await Clipboard.setData(ClipboardData(text: link));
              showMessage(m, l.shareLinkCopied);
            },
            icon: const Icon(Icons.link),
            label: Text(l.shareCopyLink),
          ),
          const SizedBox(height: 6),
          Text(l.shareLinkHint, style: Theme.of(context).textTheme.bodySmall),
          const Divider(height: 28),
          file('schema', Icons.menu_book_outlined, l.shareSchema, l.shareSchemaHint),
          file('tandoor', Icons.restaurant_menu, l.shareTandoor, l.shareTandoorHint),
          file('brewlist', Icons.coffee_outlined, l.shareBrewList, l.shareBrewListHint),
        ]),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(l.commonClose))],
    );
  }
}
