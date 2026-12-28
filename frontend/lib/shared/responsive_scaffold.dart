import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/router.dart';
import '../core/theme.dart';
import '../l10n/l10n.dart';
import 'widgets.dart';

/// Shell: NavigationRail ab 700 px, sonst NavigationBar (5 Punkte + „Mehr“).
class ResponsiveScaffold extends StatelessWidget {
  const ResponsiveScaffold({super.key, required this.shell});
  final StatefulNavigationShell shell;

  void _go(int branch) => shell.goBranch(branch, initialLocation: branch == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    if (isWide(context)) {
      return Scaffold(
        body: Row(children: [
          _Rail(current: shell.currentIndex, onSelect: _go),
          const VerticalDivider(width: 1),
          Expanded(child: shell),
        ]),
      );
    }

    final dests = navDestinations;
    final idx = phonePrimaryBranches.indexOf(shell.currentIndex);
    return Scaffold(
      body: SafeArea(bottom: false, child: shell),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: KColors.border))),
        child: NavigationBar(
          selectedIndex: idx >= 0 ? idx : phonePrimaryBranches.length,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (i) {
            if (i < phonePrimaryBranches.length) {
              _go(phonePrimaryBranches[i]);
            } else {
              _showMore(context);
            }
          },
          destinations: [
            for (final b in phonePrimaryBranches)
              NavigationDestination(
                icon: Icon(dests[b].icon),
                selectedIcon: Icon(dests[b].selectedIcon),
                label: dests[b].short ?? dests[b].label,
              ),
            NavigationDestination(icon: const Icon(Icons.more_horiz), label: context.l10n.sharedNavMore),
          ],
        ),
      ),
    );
  }

  void _showMore(BuildContext context) {
    final dests = navDestinations;
    showModalBottomSheet<void>(
      context: context,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final b in phoneMoreBranches)
            ListTile(
              leading: Icon(dests[b].icon),
              title: Text(dests[b].label),
              selected: shell.currentIndex == b,
              selectedColor: KColors.copper,
              onTap: () {
                Navigator.pop(c);
                _go(b);
              },
            ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({required this.current, required this.onSelect});
  final int current;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final dests = navDestinations;
    return Container(
      width: 104,
      color: KColors.surface,
      child: SafeArea(
        right: false,
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight),
              child: IntrinsicHeight(
                child: Column(children: [
                  const SizedBox(height: 20),
                  SvgPicture.asset(themedAsset('assets/images/logo_mark.svg'), width: 48),
                  const SizedBox(height: 6),
                  const Text('BrewList', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 18),
                  for (var i = 0; i < dests.length; i++)
                    _RailItem(dest: dests[i], selected: current == i, onTap: () => onSelect(i)),
                  const Spacer(),
                  const Divider(indent: 16, endIndent: 16),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Text('v$appVersion', style: TextStyle(fontSize: 11, color: KColors.muted)),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({required this.dest, required this.selected, required this.onTap});
  final NavDest dest;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: Material(
        color: selected ? KColors.copper : Colors.transparent,
        borderRadius: KRadius.surfaceBr,
        child: InkWell(
          borderRadius: KRadius.surfaceBr,
          onTap: onTap,
          child: Semantics(
            selected: selected,
            button: true,
            child: SizedBox(
              height: 64,
              width: double.infinity,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(selected ? dest.selectedIcon : dest.icon, color: selected ? KColors.onCopper : KColors.text, size: 24),
                const SizedBox(height: 4),
                Text(
                  dest.label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: selected ? KColors.onCopper : KColors.text,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Seiteninhalt mit einheitlichem Rand.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.child, this.scroll = false, this.maxWidth});
  final Widget child;
  final bool scroll;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final pad = isWide(context) ? const EdgeInsets.fromLTRB(24, 20, 24, 20) : const EdgeInsets.fromLTRB(16, 12, 16, 16);
    Widget c = child;
    if (maxWidth != null) {
      c = Align(alignment: Alignment.topCenter, child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth!), child: c));
    }
    if (scroll) return SingleChildScrollView(padding: pad, child: c);
    return Padding(padding: pad, child: c);
  }
}
