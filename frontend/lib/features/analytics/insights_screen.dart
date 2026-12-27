import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brew_math.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models/brew.dart';
import '../../data/models/coffee.dart';
import '../../data/repository.dart';
import '../../shared/responsive_scaffold.dart';
import '../../shared/widgets.dart';
import 'analytics_calc.dart';

enum _Metric { cups, grams, rating }

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  Period _period = Period.month;
  _Metric _metric = _Metric.cups;
  String? _sweetCoffeeId;

  @override
  Widget build(BuildContext context) {
    final brewsAsync = ref.watch(brewsProvider);
    final coffees = ref.watch(coffeeMapProvider);
    final wide = isWide(context);

    return Scaffold(
      body: PageBody(
        scroll: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          PageHeader(
            title: 'Einblicke',
            trailingIcon: const Icon(Icons.insights, color: KColors.copper, size: 22),
            actions: [
              if (wide) _periodSelector(),
            ],
          ),
          if (!wide) ...[_periodSelector(), const SizedBox(height: 12)],
          AsyncBody(
            value: brewsAsync,
            builder: (brews) {
              if (brews.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: EmptyState(title: 'Noch keine Daten', message: 'Statistiken erscheinen, sobald Brühungen geloggt sind.'),
                );
              }
              final a = Analytics(brews: brews, coffees: coffees, period: _period);
              return _dashboard(a, brews, coffees);
            },
          ),
        ]),
      ),
    );
  }

  Widget _periodSelector() => SegmentedButton<Period>(
        showSelectedIcon: false,
        segments: [for (final p in Period.values) ButtonSegment(value: p, label: Text(p.label))],
        selected: {_period},
        onSelectionChanged: (s) => setState(() => _period = s.first),
      );

  Widget _dashboard(Analytics a, List<Brew> all, Map<String, Coffee> coffees) {
    final fav = a.favoriteMethod;
    final kpis = [
      ('Brühungen', '${a.brewCount}', 'Ø ${Fmt.num_(a.avgPerDay, decimals: 1)} / Tag', Icons.local_cafe_outlined),
      ('Verbrauch', Fmt.kg(a.gramsUsed), '${Fmt.num_(a.brewCount == 0 ? 0 : a.gramsUsed / a.brewCount)} g / Tasse', Icons.scale_outlined),
      // Kosten der getrunkenen Tassen; die Käufe im Zeitraum stehen darunter.
      (
        'Kaffeekosten',
        Fmt.eur(a.consumptionCost),
        '${a.avgCostPerCup == null ? 'Ø –' : 'Ø ${Fmt.eur(a.avgCostPerCup)}'} / Tasse · Käufe ${Fmt.eur(a.spend)}',
        Icons.euro,
      ),
      (
        'Top-Methode',
        fav == null ? '–' : fav.key.label,
        '${fav == null ? '' : '${(fav.fraction * 100).round()} % · '}Ø ${a.avgRating == 0 ? '–' : Fmt.num_(a.avgRating)} ★',
        Icons.favorite_outline,
      ),
    ];

    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth >= 1000 ? 4 : 2;
      final twoCol = c.maxWidth >= 900;
      final w = (c.maxWidth - (cols - 1) * 12) / cols;

      final line = _ChartPanel(
        title: 'Verlauf',
        trailing: SegmentedButton<_Metric>(
          showSelectedIcon: false,
          style: const ButtonStyle(visualDensity: VisualDensity.compact),
          segments: const [
            ButtonSegment(value: _Metric.cups, label: Text('Tassen')),
            ButtonSegment(value: _Metric.grams, label: Text('Gramm')),
            ButtonSegment(value: _Metric.rating, label: Text('Ø ★')),
          ],
          selected: {_metric},
          onSelectionChanged: (s) => setState(() => _metric = s.first),
        ),
        child: SizedBox(height: 240, child: _LineChart(points: a.series, metric: _metric)),
      );

      final origins = _ChartPanel(title: 'Herkunftsländer', child: _Donut(shares: [for (final s in a.originShares) (s.key, s.count, s.fraction)]));
      final methods = _ChartPanel(title: 'Zubereitungsarten', child: _Donut(shares: [for (final s in a.methodShares) (s.key.label, s.count, s.fraction)]));
      final cloud = _ChartPanel(title: 'Aromen-Tag-Cloud', child: _TagCloud(weights: a.aromaWeights));
      final ranking = _ChartPanel(title: 'Top-Sorten', child: _Ranking(items: a.topCoffees()));
      final sweet = _ChartPanel(title: 'Sweet-Spot', child: _sweetSpot(all, coffees));

      Widget row(List<Widget> items) => twoCol
          ? IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (final (i, w) in items.indexed) ...[if (i > 0) const SizedBox(width: 16), Expanded(child: w)],
              ]),
            )
          : Column(children: [for (final (i, w) in items.indexed) ...[if (i > 0) const SizedBox(height: 16), w]]);

      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(spacing: 12, runSpacing: 12, children: [
          for (final (label, value, sub, icon) in kpis)
            SizedBox(width: w, child: _Kpi(label: label, value: value, sub: sub, icon: icon)),
        ]),
        const SizedBox(height: 16),
        line,
        const SizedBox(height: 16),
        row([origins, methods]),
        const SizedBox(height: 16),
        cloud,
        const SizedBox(height: 16),
        row([ranking, sweet]),
        const SizedBox(height: 24),
      ]);
    });
  }

  Widget _sweetSpot(List<Brew> all, Map<String, Coffee> coffees) {
    final withRatings = all.where((b) => b.rating > 0).map((b) => b.coffeeId).toSet().where(coffees.containsKey).toList();
    if (withRatings.isEmpty) {
      return const Text('Bewerte Brühungen, um die besten Parameter je Sorte zu sehen.', style: TextStyle(color: KColors.muted));
    }
    final id = withRatings.contains(_sweetCoffeeId) ? _sweetCoffeeId! : withRatings.first;
    final s = Analytics.sweetSpot(all, id);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      DropdownButtonFormField<String>(
        borderRadius: KRadius.surfaceBr,
        initialValue: id,
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'Sorte', isDense: true),
        items: [for (final c in withRatings) DropdownMenuItem(value: c, child: Text(coffees[c]!.name, overflow: TextOverflow.ellipsis))],
        onChanged: (v) => setState(() => _sweetCoffeeId = v),
      ),
      const SizedBox(height: 12),
      if (s != null) ...[
        Text('Basierend auf den ${s.basedOn} bestbewerteten Brühungen (Ø ${Fmt.num_(s.rating)} ★)',
            style: const TextStyle(fontSize: 12.5, color: KColors.muted)),
        const SizedBox(height: 10),
        // Bewusst kein GridView: der Karten-Row nutzt IntrinsicHeight, und
        // ein GridView meldet keine intrinsische Höhe (→ Überlauf).
        for (final (i, pair) in [
          [
            ValueTile(label: 'Temperatur', value: Fmt.temp(s.tempC), icon: const Icon(Icons.thermostat_outlined, size: 16)),
            ValueTile(label: 'Ratio', value: s.ratio == null ? '–' : BrewMath.ratioLabel(s.ratio!), icon: const Icon(Icons.balance_outlined, size: 16)),
          ],
          [
            ValueTile(label: 'Mahlgrad', value: s.grindSetting ?? '–', icon: const Icon(Icons.tune, size: 16)),
            ValueTile(label: 'Methode', value: s.method?.label ?? '–', icon: s.method == null ? null : MethodIcon(s.method!, size: 16)),
          ],
        ].indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: pair[0]),
              const SizedBox(width: 8),
              Expanded(child: pair[1]),
            ]),
          ),
        ],
        if (s.grinder != null)
          Padding(padding: const EdgeInsets.only(top: 6), child: Text('Mühle: ${s.grinder}', style: const TextStyle(fontSize: 12.5, color: KColors.muted))),
      ],
    ]);
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.label, required this.value, required this.sub, required this.icon});
  final String label;
  final String value;
  final String sub;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: KColors.copperTint, borderRadius: KRadius.controlBr),
              child: Icon(icon, size: 18, color: KColors.copper),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: const TextStyle(color: KColors.muted, fontSize: 13), overflow: TextOverflow.ellipsis)),
          ]),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, fontFeatures: tabular)),
          ),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(fontSize: 12.5, color: KColors.muted), maxLines: 2, overflow: TextOverflow.ellipsis),
        ]),
      );
}

class _ChartPanel extends StatelessWidget {
  const _ChartPanel({required this.title, required this.child, this.trailing});
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Panel(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 8,
            children: [Text(title, style: Theme.of(context).textTheme.titleLarge), ?trailing],
          ),
          const SizedBox(height: 12),
          child,
        ]),
      );
}

class _LineChart extends StatelessWidget {
  const _LineChart({required this.points, required this.metric});
  final List<SeriesPoint> points;
  final _Metric metric;

  double _v(SeriesPoint p) => switch (metric) {
        _Metric.cups => p.cups.toDouble(),
        _Metric.grams => p.grams,
        _Metric.rating => p.avgRating,
      };

  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[
      for (final (i, p) in points.indexed)
        if (metric != _Metric.rating || p.avgRating > 0) FlSpot(i.toDouble(), _v(p)),
    ];
    // „Schöne“ Achsen: ganzzahlige Schritte für Tassen/Gramm, 1er-Schritte für Sterne.
    final rawMax = spots.map((s) => s.y).maxOrNull ?? 1;
    final interval = metric == _Metric.rating ? 1.0 : _niceStep(math.max(rawMax, 1) / 4);
    final maxY = metric == _Metric.rating ? 5.0 : (math.max(rawMax, 1) / interval).ceil() * interval;
    final byDay = points.length > 12 || points.length == 7;
    final step = (points.length / 6).ceil().clamp(1, 1000);

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: math.max(1, points.length - 1).toDouble(),
        minY: 0,
        maxY: maxY,
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: interval,
          getDrawingHorizontalLine: (_) => const FlLine(color: KColors.border, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: interval,
              getTitlesWidget: (v, m) => Text(Fmt.num_(v, decimals: metric == _Metric.rating ? 1 : 0),
                  style: const TextStyle(fontSize: 11, color: KColors.muted, fontFeatures: tabular)),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: 26,
              getTitlesWidget: (v, m) {
                final i = v.round();
                if (i < 0 || i >= points.length || (points.length - 1 - i) % step != 0) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(points[i].label, style: const TextStyle(fontSize: 11, color: KColors.muted)),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => KColors.text,
            getTooltipItems: (spots) => [
              for (final s in spots)
                LineTooltipItem(
                  '${points[s.x.round()].label}\n${Fmt.num_(s.y, decimals: 1)} ${metric == _Metric.cups ? 'Tassen' : metric == _Metric.grams ? 'g' : '★'}',
                  const TextStyle(color: Colors.white, fontSize: 12),
                ),
            ],
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            // Tageswerte gerade verbinden (keine Wellen zwischen 0 und 1 Tasse).
            isCurved: !byDay,
            preventCurveOverShooting: true,
            color: KColors.copper,
            barWidth: 3,
            dotData: FlDotData(show: points.length <= 31, getDotPainter: (_, _, _, _) => FlDotCirclePainter(radius: 3, color: KColors.copper, strokeWidth: 0)),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [KColors.copper.withValues(alpha: 0.25), KColors.copper.withValues(alpha: 0.0)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

double _niceStep(double raw) {
  if (raw <= 1) return 1;
  final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
  for (final m in [1, 2, 2.5, 5, 10]) {
    if (raw <= m * mag) return (m * mag).ceilToDouble();
  }
  return 10 * mag;
}

class _Donut extends StatelessWidget {
  const _Donut({required this.shares});
  final List<(String, int, double)> shares;

  @override
  Widget build(BuildContext context) {
    if (shares.isEmpty) return const Text('Keine Daten', style: TextStyle(color: KColors.muted));
    // Kleine Anteile zu „Sonstige“ zusammenfassen.
    final top = shares.take(5).toList();
    final rest = shares.skip(5).toList();
    if (rest.isNotEmpty) {
      top.add(('Sonstige', rest.fold(0, (s, e) => s + e.$2), rest.fold(0.0, (s, e) => s + e.$3)));
    }
    return Row(children: [
      SizedBox(
        width: 150,
        height: 150,
        child: PieChart(PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 42,
          sections: [
            for (final (i, s) in top.indexed)
              PieChartSectionData(
                value: s.$2.toDouble(),
                color: KColors.chart[i % KColors.chart.length],
                radius: 28,
                showTitle: false,
              ),
          ],
        )),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final (i, s) in top.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                Container(width: 12, height: 12, decoration: BoxDecoration(color: KColors.chart[i % KColors.chart.length], borderRadius: KRadius.controlBr)),
                const SizedBox(width: 8),
                Expanded(child: Text(s.$1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5))),
                Text('${(s.$3 * 100).round()} %', style: const TextStyle(fontWeight: FontWeight.w600, fontFeatures: tabular)),
              ]),
            ),
        ]),
      ),
    ]);
  }
}

class _TagCloud extends StatelessWidget {
  const _TagCloud({required this.weights});
  final Map<String, int> weights;

  @override
  Widget build(BuildContext context) {
    if (weights.isEmpty) {
      return const Text('Noch keine Geschmacksnoten bei den gebrühten Kaffees hinterlegt.', style: TextStyle(color: KColors.muted));
    }
    final entries = weights.entries.take(30).toList();
    final max = entries.first.value;
    final min = entries.last.value;
    double scale(int v) => max == min ? 1 : (v - min) / (max - min);
    // Alphabetisch mischen, damit große Tags nicht nur vorne stehen.
    entries.sort((a, b) => a.key.compareTo(b.key));
    return Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
      for (final e in entries)
        Tooltip(
          message: '${e.value}× gebrüht',
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10 + 6 * scale(e.value), vertical: 5 + 3 * scale(e.value)),
            decoration: BoxDecoration(color: KColors.sand, borderRadius: KRadius.pillBr),
            child: Text(
              e.key,
              style: TextStyle(
                fontSize: 12.5 + 10 * scale(e.value),
                fontWeight: scale(e.value) > 0.6 ? FontWeight.w700 : FontWeight.w500,
                color: KColors.text,
              ),
            ),
          ),
        ),
    ]);
  }
}

class _Ranking extends StatelessWidget {
  const _Ranking({required this.items});
  final List<RankedCoffee> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const Text('Noch keine bewerteten Brühungen im Zeitraum.', style: TextStyle(color: KColors.muted));
    return Column(children: [
      for (final (i, r) in items.indexed)
        InkWell(
          onTap: () => context.go('/coffees/${r.coffee.id}'),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: i == 0 ? KColors.copper : KColors.surfaceAlt, shape: BoxShape.circle),
                child: Text('${i + 1}', style: TextStyle(fontWeight: FontWeight.w700, color: i == 0 ? Colors.white : KColors.text)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(r.coffee.name, style: const TextStyle(fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                  Text('${r.brews} bewertete Brühungen', style: const TextStyle(fontSize: 12, color: KColors.muted)),
                ]),
              ),
              RatingStars(r.avgRating, showValue: true),
            ]),
          ),
        ),
    ]);
  }
}
