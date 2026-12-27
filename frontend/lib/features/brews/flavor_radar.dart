import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../l10n/l10n.dart';

/// 5-Achsen-Geschmacksrad: Säure, Süße, Körper, Bitterkeit, Aroma (1–5).
class FlavorRadar extends StatelessWidget {
  const FlavorRadar({super.key, required this.values, this.compare, this.size = 260});

  /// Reihenfolge: Säure, Süße, Körper, Bitterkeit, Aroma.
  final List<double> values;

  /// Optional: Vergleichsfläche (z. B. Ø der Sorte), dünn in Hellkupfer.
  final List<double>? compare;
  final double size;

  static List<String> axesOf(AppLocalizations l) => [l.brewsAcidity, l.brewsSweetness, l.brewsBody, l.brewsBitterness, l.brewsAroma];

  @override
  Widget build(BuildContext context) {
    final axes = axesOf(context.l10n);
    RadarDataSet set(List<double> v, Color fill, Color border, double width) => RadarDataSet(
          dataEntries: [for (final e in v) RadarEntry(value: e.clamp(0, 5).toDouble())],
          fillColor: fill,
          borderColor: border,
          borderWidth: width,
          entryRadius: 3,
        );

    return Semantics(
      label: context.l10n.brewsFlavorWheelSemantics([for (var i = 0; i < 5; i++) '${axes[i]} ${values[i].toStringAsFixed(0)}'].join(', ')),
      child: SizedBox(
        height: size,
        child: RadarChart(
          RadarChartData(
            dataSets: [
              // Unsichtbarer Rahmen-Datensatz fixiert die Skala auf 0–5.
              set(const [5, 5, 5, 5, 5], Colors.transparent, Colors.transparent, 0),
              set(const [0, 0, 0, 0, 0], Colors.transparent, Colors.transparent, 0),
              if (compare != null) set(compare!, KColors.copperLight.withValues(alpha: 0.12), KColors.copperLight, 1.5),
              set(values, KColors.copper.withValues(alpha: 0.35), KColors.copper, 2.5),
            ],
            radarShape: RadarShape.polygon,
            radarBackgroundColor: Colors.transparent,
            radarBorderData: const BorderSide(color: KColors.border, width: 1.5),
            gridBorderData: const BorderSide(color: KColors.border, width: 1),
            tickBorderData: const BorderSide(color: KColors.border, width: 1),
            tickCount: 4,
            ticksTextStyle: const TextStyle(color: Colors.transparent, fontSize: 1),
            titlePositionPercentageOffset: 0.12,
            titleTextStyle: const TextStyle(color: KColors.text, fontSize: 13, fontWeight: FontWeight.w600),
            getTitle: (i, angle) => RadarChartTitle(text: axes[i]),
            radarTouchData: RadarTouchData(enabled: false),
          ),
        ),
      ),
    );
  }
}
