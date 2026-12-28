import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/inventory.dart';
import '../core/theme.dart';
import '../data/models/coffee.dart';
import '../data/models/enums.dart';
import '../data/pb_client.dart';
import '../l10n/l10n.dart';

/// Breakpoint laut Spezifikation: ab 700 px NavigationRail + Mehrspalten-Layouts.
bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= 700;

/// Schwarzes Brühmethoden-Icon (SVG).
class MethodIcon extends StatelessWidget {
  const MethodIcon(this.method, {super.key, this.size = 24, this.color});
  final BrewMethod method;
  final double size;

  /// Standard: Textfarbe der aktiven Palette.
  final Color? color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        method.icon,
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color ?? KColors.text, BlendMode.srcIn),
        semanticsLabel: method.label,
      );
}

class SvgIcon extends StatelessWidget {
  const SvgIcon(this.asset, {super.key, this.size = 24, this.color});
  final String asset;
  final double size;

  /// Standard: Textfarbe der aktiven Palette.
  final Color? color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        asset,
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color ?? KColors.text, BlendMode.srcIn),
      );
}

/// Kupferne Sterne (Anzeige), halbe Sterne möglich.
class RatingStars extends StatelessWidget {
  const RatingStars(this.rating, {super.key, this.size = 16, this.showValue = false});
  final double rating;
  final double size;
  final bool showValue;

  @override
  Widget build(BuildContext context) {
    if (showValue) {
      return Row(mainAxisSize: MainAxisSize.min, children: [
        Text(
          rating <= 0 ? '–' : Fmt.num_(rating),
          style: TextStyle(
            color: KColors.copper,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.95,
            fontFeatures: tabular,
          ),
        ),
        const SizedBox(width: 3),
        Icon(Icons.star_rounded, color: KColors.copper, size: size * 1.1),
      ]);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            rating >= i
                ? Icons.star_rounded
                : rating >= i - 0.5
                    ? Icons.star_half_rounded
                    : Icons.star_outline_rounded,
            color: KColors.copper,
            size: size,
          ),
      ],
    );
  }
}

/// Bewertungs-Eingabe in 0,5er-Schritten (Tippen links/rechts auf dem Stern).
class RatingInput extends StatelessWidget {
  const RatingInput({super.key, required this.value, required this.onChanged, this.size = 36});
  final double value;
  final ValueChanged<double> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          SizedBox(
            width: size + 8,
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  value >= i
                      ? Icons.star_rounded
                      : value >= i - 0.5
                          ? Icons.star_half_rounded
                          : Icons.star_outline_rounded,
                  color: KColors.copper,
                  size: size,
                ),
                Row(children: [
                  Expanded(
                    child: Semantics(
                      button: true,
                      label: context.l10n.sharedStarsHalf(Fmt.num_(i - 0.5)),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onChanged(value == i - 0.5 ? 0 : i - 0.5),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Semantics(
                      button: true,
                      label: context.l10n.sharedStars(i),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onChanged(value == i.toDouble() ? 0 : i.toDouble()),
                      ),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        const SizedBox(width: 8),
        Text(
          value <= 0 ? '–' : Fmt.num_(value),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: KColors.copper, fontFeatures: tabular),
        ),
      ],
    );
  }
}

/// Kupferner Füllstandsbalken.
class FillBar extends StatelessWidget {
  const FillBar({super.key, required this.value, this.height = 8, this.color});
  final double value;
  final double height;

  /// Standard: Kupfer.
  final Color? color;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: LinearProgressIndicator(
          value: value.clamp(0, 1),
          minHeight: height,
          backgroundColor: KColors.border,
          color: color ?? KColors.copper,
        ),
      );
}

/// Farbe für Bestandsanzeigen: Kupfer normal, Ocker knapp, Rot leer.
Color stockColor(Coffee c) => switch (c.stockLevel) {
      StockLevel.ok => KColors.copper,
      StockLevel.low => KColors.warning,
      StockLevel.out => KColors.negative,
    };

/// Beiger Badge mit schwarzer Glocke: Röstung älter als 90 Tage.
class FreshnessBadge extends StatelessWidget {
  const FreshnessBadge({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: context.l10n.sharedFreshnessTooltip('${Freshness.warnAfterDays}'),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 8, vertical: 4),
          decoration: BoxDecoration(
            color: KColors.sand,
            borderRadius: KRadius.controlBr,
            border: Border.all(color: KColors.border),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.notifications_active_outlined, size: 15, color: KColors.text),
            if (!compact) ...[
              const SizedBox(width: 4),
              Text(context.l10n.sharedFreshnessBadge('${Freshness.warnAfterDays}'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ]),
        ),
      );
}

/// Kleines Tag (Kupfer-Rahmen) für Methoden, Autoren, Fokus.
class Tag extends StatelessWidget {
  const Tag(this.label, {super.key, this.icon, this.filled = false});
  final String label;
  final Widget? icon;
  final bool filled;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: filled ? KColors.copperTint : Colors.transparent,
          borderRadius: KRadius.pillBr,
          border: Border.all(color: KColors.copperLight),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[icon!, const SizedBox(width: 4)],
          Text(label, style: TextStyle(fontSize: 12, color: KColors.text, fontWeight: FontWeight.w500)),
        ]),
      );
}

/// Panel: Fläche mit feiner Kante und warmem Schatten.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color, this.border});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? KColors.surface,
          borderRadius: KRadius.surfaceBr,
          border: border ?? Border.all(color: KColors.border),
          boxShadow: KShadow.card,
        ),
        child: child,
      );
}

/// Seitenkopf mit Titel, optionalem Untertitel und Aktionen.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.subtitle, this.actions = const [], this.trailingIcon});
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(
                  child: Text(
                    title,
                    // Lange Titel auf schmalen Geräten kleiner statt abgeschnitten.
                    style: isWide(context) ? t.headlineMedium : t.headlineMedium?.copyWith(fontSize: 24),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (trailingIcon != null) ...[const SizedBox(width: 8), trailingIcon!],
              ]),
              if (subtitle != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(subtitle!, style: t.bodyMedium?.copyWith(color: KColors.muted)),
                ),
            ]),
          ),
          ...actions.expand((a) => [const SizedBox(width: 8), a]),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 4),
        child: Row(children: [
          Expanded(child: Text(text, style: Theme.of(context).textTheme.titleLarge)),
          ?trailing,
        ]),
      );
}

/// Leerzustand mit Illustration.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, this.message, this.action});
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SvgPicture.asset(themedAsset('assets/images/empty_state.svg'), width: 150),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Text(message!, textAlign: TextAlign.center, style: TextStyle(color: KColors.muted)),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 16), action!],
          ]),
        ),
      );
}

/// Einheitliche Lade-/Fehleranzeige für AsyncValue.
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody({super.key, required this.value, required this.builder});
  final AsyncValue<T> value;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    final v = value.value;
    if (v != null) return builder(v);
    if (value.hasError) return ConnectionError(error: value.error!);
    return const Center(child: CircularProgressIndicator());
  }
}

class ConnectionError extends ConsumerWidget {
  const ConnectionError({super.key, required this.error});
  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) => EmptyState(
        title: context.l10n.sharedNoConnectionTitle,
        message: context.l10n.sharedNoConnectionMessage(ref.watch(serverUrlProvider)),
        action: OutlinedButton.icon(
          onPressed: () => ref.invalidate(pbProvider),
          icon: const Icon(Icons.refresh),
          label: Text(context.l10n.commonRetry),
        ),
      );
}

/// Kaffeetüten-Bild oder Platzhalter.
class CoffeeImage extends ConsumerWidget {
  const CoffeeImage({super.key, required this.coffee, this.thumb = '400x0', this.fit = BoxFit.cover});
  final Coffee coffee;
  final String thumb;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = fileUrl(ref.watch(serverUrlProvider), coffee.collectionId, coffee.id, coffee.image, thumb: thumb);
    return NetworkOrPlaceholder(url: url, placeholder: 'assets/images/coffee_bag_placeholder.svg', fit: fit);
  }
}

/// Illustrationen gibt es in einer hellen und einer dunklen Fassung
/// (`name.svg` / `name_dark.svg`).
String themedAsset(String asset) => KColors.isDark ? asset.replaceFirst(RegExp(r'\.svg$'), '_dark.svg') : asset;

class NetworkOrPlaceholder extends StatelessWidget {
  const NetworkOrPlaceholder({super.key, required this.url, required this.placeholder, this.fit = BoxFit.cover});
  final String url;
  final String placeholder;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final ph = SvgPicture.asset(themedAsset(placeholder), fit: BoxFit.cover);
    if (url.isEmpty) return ph;
    return Image.network(
      url,
      fit: fit,
      errorBuilder: (_, _, _) => ph,
      loadingBuilder: (c, child, p) => p == null ? child : Container(color: KColors.surfaceAlt),
    );
  }
}

/// Kennzahl-Kachel mit großer Zahl.
class ValueTile extends StatelessWidget {
  const ValueTile({super.key, required this.label, required this.value, this.icon, this.accent = false});
  final String label;
  final String value;
  final Widget? icon;
  final bool accent;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: KColors.surface,
          borderRadius: KRadius.surfaceBr,
          border: Border.all(color: KColors.border),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            if (icon != null) ...[icon!, const SizedBox(width: 6)],
            Expanded(
              child: Text(label,
                  style: TextStyle(fontSize: 12.5, color: KColors.muted), overflow: TextOverflow.ellipsis),
            ),
          ]),
          const SizedBox(height: 6),
          Container(height: 2, width: 22, color: KColors.copper),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: accent ? KColors.copper : KColors.text,
                fontFeatures: tabular,
              ),
            ),
          ),
        ]),
      );
}

/// Zeigt einen Dialog auf Tablet/PC bzw. einen Vollbild-Dialog auf dem Handy.
Future<T?> showAdaptiveModal<T>(BuildContext context, {required WidgetBuilder builder, double maxWidth = 720}) {
  if (isWide(context)) {
    return showDialog<T>(
      context: context,
      builder: (c) => Dialog(
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: 860),
          child: builder(c),
        ),
      ),
    );
  }
  return showDialog<T>(
    context: context,
    useSafeArea: false,
    builder: (c) => Dialog.fullscreen(backgroundColor: KColors.background, child: builder(c)),
  );
}

Future<bool> confirm(BuildContext context, {required String title, String? message, String? ok}) async {
  final l = context.l10n;
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.commonCancel)),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(ok ?? l.commonDelete)),
      ],
    ),
  );
  return r ?? false;
}

void showMessage(ScaffoldMessengerState messenger, String text, {SnackBarAction? action}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), action: action, persist: false));
}
