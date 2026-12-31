import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brew_math.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/chime.dart';
import '../../data/models/brew.dart';
import '../../data/models/coffee.dart';
import '../../data/models/enums.dart';
import '../../data/models/recipe.dart';
import '../../data/repository.dart';
import '../../data/scale/scale_service.dart';
import '../../data/settings_store.dart';
import '../../data/wake_lock.dart';
import '../../l10n/l10n.dart';
import '../../shared/responsive_scaffold.dart';
import '../../shared/widgets.dart';
import '../equipment/equipment_screen.dart';

/// Startparameter des Assistenten (aus URL-Query).
class AssistantSetup {
  const AssistantSetup({
    this.recipeId,
    this.coffeeId,
    this.method,
    this.doseG,
    this.ratio,
    this.tempC,
    this.grinder,
    this.grindSetting,
  });

  final String? recipeId;
  final String? coffeeId;
  final BrewMethod? method;
  final double? doseG;
  final double? ratio;
  final double? tempC;
  final String? grinder;
  final String? grindSetting;

  factory AssistantSetup.fromQuery(Map<String, String> q) => AssistantSetup(
        recipeId: q['recipe'],
        coffeeId: q['coffee'],
        method: q['method'] == null ? null : BrewMethod.fromApi(q['method']),
        doseG: double.tryParse(q['dose'] ?? ''),
        ratio: double.tryParse(q['ratio'] ?? ''),
        tempC: double.tryParse(q['temp'] ?? ''),
        grinder: q['grinder'],
        grindSetting: q['grind'],
      );

  static String toLocation({
    String? recipeId,
    String? coffeeId,
    BrewMethod? method,
    double? doseG,
    double? ratio,
    double? tempC,
    String? grinder,
    String? grindSetting,
  }) =>
      Uri(path: '/brew', queryParameters: {
        'recipe': ?recipeId,
        'coffee': ?coffeeId,
        'method': ?method?.api,
        'dose': ?doseG?.toString(),
        'ratio': ?ratio?.toString(),
        'temp': ?tempC?.toString(),
        if (grinder != null && grinder.isNotEmpty) 'grinder': grinder,
        if (grindSetting != null && grindSetting.isNotEmpty) 'grind': grindSetting,
      }).toString();
}

class BrewAssistantScreen extends ConsumerStatefulWidget {
  const BrewAssistantScreen({super.key, this.setup = const AssistantSetup()});
  final AssistantSetup setup;

  @override
  ConsumerState<BrewAssistantScreen> createState() => _BrewAssistantScreenState();
}

class _BrewAssistantScreenState extends ConsumerState<BrewAssistantScreen> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  Duration _accumulated = Duration.zero;
  Duration _runStart = Duration.zero;
  bool _running = false;
  double _elapsed = 0;

  String? _coffeeId;
  String? _recipeId; // null = freier Modus
  bool _initialized = false;
  double _dose = 15;
  double _ratio = 16;
  double? _temp;
  BrewMethod _freeMethod = BrewMethod.v60;

  @override
  void dispose() {
    _ticker.dispose();
    WakeLock.disable();
    super.dispose();
  }

  void _initFrom(List<Recipe> recipes, List<Coffee> coffees) {
    if (_initialized) return;
    _initialized = true;
    final s = widget.setup;
    final settings = ref.read(settingsProvider);
    Recipe? r = s.recipeId == null ? null : recipes.firstWhereOrNull((e) => e.id == s.recipeId);
    final method = s.method ?? (s.recipeId == null && s.doseG == null ? settings.defaultMethod : null);
    if (r == null && method != null && s.doseG == null) {
      r = recipes.firstWhereOrNull((e) => e.method == method && e.isPreset) ?? recipes.firstWhereOrNull((e) => e.method == method);
    }
    r ??= s.doseG == null ? recipes.firstOrNull : null;
    _recipeId = r?.id;
    _freeMethod = method ?? r?.method ?? settings.defaultMethod;
    _dose = s.doseG ?? r?.defaultDoseG ?? settings.defaultDoseG;
    _ratio = s.ratio ?? r?.defaultRatio ?? settings.defaultRatio;
    _temp = s.tempC ?? r?.waterTempC ?? settings.defaultTempC;
    final active = coffees.where((c) => c.status == CoffeeStatus.active).toList();
    _coffeeId = s.coffeeId ?? (active.length == 1 ? active.first.id : null);
  }

  // ------------------------------------------------------------------ Timer

  void _onTick(Duration d) {
    final e = (_accumulated + d - _runStart).inMilliseconds / 1000.0;
    final cue = BrewMath.cueBetween(_scaled?.phases ?? const [], _elapsed, e);
    setState(() => _elapsed = e);
    if (cue != null) _signal(cue);
  }

  void _signal(TimerCue cue) {
    if (cue != TimerCue.tick) HapticFeedback.mediumImpact();
    if (!ref.read(settingsProvider).timerSound) return;
    Chime.play(switch (cue) {
      TimerCue.tick => const [(660, 0.09)],
      TimerCue.phase => const [(880, 0.16), (1175, 0.3)],
      TimerCue.done => const [(784, 0.16), (988, 0.16), (1319, 0.5)],
    });
  }

  void _toggle() {
    Chime.unlock();
    if (_running) {
      _ticker.stop();
      _accumulated = Duration(milliseconds: (_elapsed * 1000).round());
      WakeLock.disable();
    } else {
      _runStart = Duration.zero;
      _ticker.start();
      WakeLock.enable();
    }
    setState(() => _running = !_running);
  }

  void _reset() {
    _ticker.stop();
    WakeLock.disable();
    setState(() {
      _running = false;
      _accumulated = Duration.zero;
      _elapsed = 0;
    });
  }

  Recipe? get _recipe => _recipeId == null ? null : ref.read(recipeMapProvider)[_recipeId];

  Recipe? get _scaled {
    final r = _recipe;
    return r == null ? null : BrewMath.scaleRecipe(r, doseG: _dose, ratio: _ratio);
  }

  BrewMethod get _method => _recipe?.method ?? _freeMethod;

  double get _water => BrewMath.water(_dose, _ratio);

  Future<void> _finish() async {
    final scale = ref.read(scaleProvider);
    if (_running) _toggle();
    final settings = ref.read(settingsProvider);
    final router = GoRouter.of(context);
    Brew? last;
    if (_coffeeId != null) {
      try {
        last = await ref.read(repositoryProvider).lastBrewFor(_coffeeId!);
      } catch (_) {
        // Ohne Verbindung einfach ohne Vorlage weiter.
      }
    }
    final draft = BrewDraft(
      coffeeId: _coffeeId,
      recipeId: _recipeId,
      method: _method,
      doseG: _dose,
      waterG: scale.connected && scale.grams > 1 ? double.parse(scale.grams.toStringAsFixed(1)) : _water,
      waterTempC: _temp,
      grinder: widget.setup.grinder ?? (last?.grinder.isNotEmpty == true ? last!.grinder : settings.defaultGrinder),
      grindSetting: widget.setup.grindSetting ?? last?.grindSetting,
      brewTimeSec: _elapsed.round(),
    );
    router.go('/log/new', extra: draft);
  }

  // ------------------------------------------------------------------ Build

  @override
  Widget build(BuildContext context) {
    final recipesAsync = ref.watch(recipesProvider);
    final coffeesAsync = ref.watch(coffeesProvider);
    final wide = isWide(context);
    final l = context.l10n;

    return Scaffold(
      body: PageBody(
        child: AsyncBody(
          value: recipesAsync,
          builder: (recipes) {
            final coffees = coffeesAsync.value ?? const <Coffee>[];
            _initFrom(recipes, coffees);
            final scaled = _scaled;
            final phases = scaled?.phases ?? const <RecipePhase>[];
            final total = phases.isEmpty ? 0 : scaled!.totalDurationSec;

            final setupCard = _SetupCard(
              coffees: coffees,
              recipes: recipes,
              coffeeId: _coffeeId,
              recipeId: _recipeId,
              dose: _dose,
              ratio: _ratio,
              temp: _temp,
              method: _method,
              bloomG: BrewMath.recipeBloom(_scaled) ?? BrewMath.bloom(_dose),
              locked: _running || _elapsed > 0,
              onCoffee: (id) => setState(() => _coffeeId = id),
              onRecipe: (id) {
                final r = id == null ? null : ref.read(recipeMapProvider)[id];
                setState(() {
                  _recipeId = id;
                  if (r != null) {
                    _dose = r.defaultDoseG;
                    _ratio = r.defaultRatio;
                    _temp = r.waterTempC;
                  }
                });
              },
              onDose: (v) => setState(() => _dose = v),
              onRatio: (v) => setState(() => _ratio = v),
              onMethod: (m) => setState(() => _freeMethod = m),
            );

            final timeline = _PhaseTimeline(phases: phases, elapsed: _elapsed, started: _elapsed > 0);

            final controls = _Controls(
              running: _running,
              canReset: _elapsed > 0,
              onToggle: _toggle,
              onReset: _reset,
              onFinish: _elapsed > 0 ? _finish : null,
            );
            final weight = _WeightPanel(phases: phases, elapsed: _elapsed, totalWater: _water);
            final ring = _CircleTimer(
              elapsed: _elapsed,
              totalSec: total,
              label: _phaseLabel(l, phases),
              next: _elapsed > 0 ? _nextLabel(l, phases) : null,
              urgent: _running && (BrewMath.secondsToNext(phases, _elapsed) ?? 99) <= 3,
              size: wide ? 300 : 210,
            );
            // Auf dem Handy stehen die Bedienknöpfe direkt unter dem Ring,
            // damit „Start“ ohne Scrollen erreichbar ist.
            final timerCol = Column(
              mainAxisSize: MainAxisSize.min,
              children: wide
                  ? [ring, const SizedBox(height: 16), weight, const SizedBox(height: 16), controls]
                  : [ring, const SizedBox(height: 14), controls, const SizedBox(height: 14), weight],
            );

            if (!wide) {
              return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
                PageHeader(title: l.timerTitle, actions: const [_SoundToggle()]),
                setupCard,
                const SizedBox(height: 16),
                timerCol,
                const SizedBox(height: 20),
                if (phases.isNotEmpty) ...[SectionTitle(l.timerSteps), timeline],
              ]);
            }

            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              PageHeader(title: l.timerTitle, subtitle: l.timerSubtitle, actions: const [_SoundToggle()]),
              Expanded(
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(
                    width: MediaQuery.sizeOf(context).width >= 1200 ? 440 : 380,
                    child: ListView(children: [
                      setupCard,
                      const SizedBox(height: 16),
                      if (phases.isNotEmpty)
                        Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          SectionTitle(l.timerStepGuide),
                          timeline,
                        ]))
                      else
                        Panel(
                          child: Text(l.timerFreeModeHint,
                              style: TextStyle(color: KColors.muted)),
                        ),
                    ]),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Panel(
                      padding: const EdgeInsets.all(24),
                      child: Center(child: SingleChildScrollView(child: timerCol)),
                    ),
                  ),
                ]),
              ),
            ]);
          },
        ),
      ),
    );
  }

  /// Countdown zum nächsten Schritt, z. B. „noch 12 s → 2. Aufguss“.
  String? _nextLabel(AppLocalizations l, List<RecipePhase> phases) {
    final left = BrewMath.secondsToNext(phases, _elapsed)?.ceil();
    if (left == null) return null;
    final next = BrewMath.phaseIndexAt(phases, _elapsed) + 1;
    return l.timerNext('$left', next < phases.length ? phases[next].title : l.timerStatusDone);
  }

  String _phaseLabel(AppLocalizations l, List<RecipePhase> phases) {
    if (phases.isEmpty) return _running ? l.timerStatusRunning : (_elapsed > 0 ? l.timerStatusPaused : l.timerStatusReady);
    final i = BrewMath.phaseIndexAt(phases, _elapsed);
    if (_elapsed == 0 && !_running) return l.timerStatusReady;
    if (i >= phases.length) return l.timerStatusDone;
    return phases[i].title;
  }
}

class _SoundToggle extends ConsumerWidget {
  const _SoundToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(settingsProvider.select((s) => s.timerSound));
    final l = context.l10n;
    return IconButton(
      tooltip: on ? l.timerSoundOff : l.timerSoundOn,
      isSelected: on,
      icon: Icon(on ? Icons.volume_up_outlined : Icons.volume_off_outlined),
      onPressed: () {
        ref.read(settingsProvider.notifier).update(ref.read(settingsProvider).copyWith(timerSound: !on));
        // Hörprobe beim Einschalten.
        if (!on) {
          Chime.unlock();
          Chime.play(const [(880, 0.16), (1175, 0.3)]);
        }
      },
    );
  }
}

// ----------------------------------------------------------------- Setup

class _SetupCard extends StatelessWidget {
  const _SetupCard({
    required this.coffees,
    required this.recipes,
    required this.coffeeId,
    required this.recipeId,
    required this.dose,
    required this.ratio,
    required this.temp,
    required this.method,
    required this.bloomG,
    required this.locked,
    required this.onCoffee,
    required this.onRecipe,
    required this.onDose,
    required this.onRatio,
    required this.onMethod,
  });

  final List<Coffee> coffees;
  final List<Recipe> recipes;
  final String? coffeeId;
  final String? recipeId;
  final double dose;
  final double ratio;
  final double? temp;
  final BrewMethod method;
  final double bloomG;
  final bool locked;
  final ValueChanged<String?> onCoffee;
  final ValueChanged<String?> onRecipe;
  final ValueChanged<double> onDose;
  final ValueChanged<double> onRatio;
  final ValueChanged<BrewMethod> onMethod;

  @override
  Widget build(BuildContext context) {
    final selectable = coffees.where((c) => c.status != CoffeeStatus.empty || c.id == coffeeId).toList();
    final espresso = ratio < 4;
    final l = context.l10n;
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!locked) const MaintenanceHint(),
        DropdownButtonFormField<String?>(
          borderRadius: KRadius.surfaceBr,
          initialValue: selectable.any((c) => c.id == coffeeId) ? coffeeId : null,
          isExpanded: true,
          decoration: InputDecoration(labelText: l.timerCoffee, prefixIcon: const Icon(Icons.coffee_outlined)),
          items: [
            DropdownMenuItem(value: null, child: Text(l.timerSelectCoffee)),
            for (final c in selectable)
              DropdownMenuItem(
                value: c.id,
                child: Text(
                  '${c.name}${c.status == CoffeeStatus.active ? ' · ${Fmt.num_(c.remainingG, decimals: 0)} g' : ' · ${l.timerCoffeeInStock}'}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: onCoffee,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String?>(
          borderRadius: KRadius.surfaceBr,
          initialValue: recipes.any((r) => r.id == recipeId) ? recipeId : null,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l.timerRecipe,
            prefixIcon: Padding(padding: const EdgeInsets.all(12), child: MethodIcon(method, size: 22)),
          ),
          items: [
            DropdownMenuItem(value: null, child: Text(l.timerFreeMode)),
            for (final r in recipes) DropdownMenuItem(value: r.id, child: Text(r.name, overflow: TextOverflow.ellipsis)),
          ],
          onChanged: locked ? null : onRecipe,
        ),
        if (recipeId == null) ...[
          const SizedBox(height: 12),
          DropdownButtonFormField<BrewMethod>(
            borderRadius: KRadius.surfaceBr,
            initialValue: method,
            decoration: InputDecoration(labelText: l.timerMethod),
            items: [for (final m in BrewMethod.values) DropdownMenuItem(value: m, child: Text(m.label))],
            onChanged: locked ? null : (m) => onMethod(m!),
          ),
        ],
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
            child: _Stepper(
              label: l.timerDose,
              value: '${Fmt.num_(dose)} g',
              onMinus: locked || dose <= 5 ? null : () => onDose(dose - 0.5),
              onPlus: locked || dose >= 80 ? null : () => onDose(dose + 0.5),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _Stepper(
              label: l.timerRatio,
              value: BrewMath.ratioLabel(ratio),
              onMinus: locked || ratio <= 1 ? null : () => onRatio(ratio - (espresso ? 0.1 : 0.5)),
              onPlus: locked || ratio >= 25 ? null : () => onRatio(ratio + (espresso ? 0.1 : 0.5)),
            ),
          ),
        ]),
        const SizedBox(height: 10),
        Wrap(spacing: 16, runSpacing: 6, children: [
          _Fact(Icons.water_drop_outlined, l.timerWater, '${Fmt.num_(BrewMath.water(dose, ratio), decimals: 1)} g'),
          _Fact(Icons.thermostat_outlined, l.timerTemperature, Fmt.temp(temp)),
          if (!espresso) _Fact(Icons.bubble_chart_outlined, l.timerBloom, '${Fmt.num_(bloomG, decimals: 0)} g'),
        ]),
      ]),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 17),
        const SizedBox(width: 4),
        Text('$label: ', style: TextStyle(color: KColors.muted, fontSize: 13)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, fontFeatures: tabular)),
      ]);
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.label, required this.value, this.onMinus, this.onPlus});
  final String label;
  final String value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(color: KColors.field, borderRadius: KRadius.controlBr, border: Border.all(color: KColors.border)),
        child: Row(children: [
          IconButton(tooltip: context.l10n.timerDecrease(label), onPressed: onMinus, icon: const Icon(Icons.remove)),
          Expanded(
            child: Column(children: [
              Text(label, style: TextStyle(fontSize: 11.5, color: KColors.muted)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, fontFeatures: tabular)),
            ]),
          ),
          IconButton(tooltip: context.l10n.timerIncrease(label), onPressed: onPlus, icon: const Icon(Icons.add)),
        ]),
      );
}

// --------------------------------------------------------------- Timeline

class _PhaseTimeline extends StatelessWidget {
  const _PhaseTimeline({required this.phases, required this.elapsed, required this.started});
  final List<RecipePhase> phases;
  final double elapsed;
  final bool started;

  @override
  Widget build(BuildContext context) {
    final current = started ? BrewMath.phaseIndexAt(phases, elapsed) : -1;
    final targets = BrewMath.cumulativeTargets(phases);
    final starts = BrewMath.phaseStarts(phases);

    return Column(children: [
      for (var i = 0; i < phases.length; i++)
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              width: 36,
              child: Column(children: [
                _StepDot(state: i < current ? 2 : (i == current ? 1 : 0), number: i + 1),
                if (i < phases.length - 1)
                  Expanded(child: Container(width: 2, color: i < current ? KColors.copper : KColors.border)),
              ]),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: i == current ? KColors.copperTint : Colors.transparent,
                  borderRadius: KRadius.controlBr,
                  border: Border.all(color: i == current ? KColors.copper : Colors.transparent),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(
                      child: Text(phases[i].title,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: i < current ? KColors.muted : KColors.text,
                          )),
                    ),
                    Text(
                      '${Fmt.duration(starts[i])}–${Fmt.duration(starts[i] + phases[i].durationSec)}',
                      style: TextStyle(fontSize: 12, color: KColors.muted, fontFeatures: tabular),
                    ),
                  ]),
                  const SizedBox(height: 2),
                  Text(
                    phases[i].waterAddG > 0
                        ? context.l10n.timerPhaseWater(Fmt.num_(phases[i].waterAddG), Fmt.num_(targets[i]))
                        : context.l10n.timerPhaseNoWater('${phases[i].durationSec}'),
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: KColors.copper, fontFeatures: tabular),
                  ),
                  if (phases[i].instruction.isNotEmpty)
                    Text(phases[i].instruction, style: TextStyle(fontSize: 13, color: KColors.muted)),
                ]),
              ),
            ),
          ]),
        ),
    ]);
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.state, required this.number});

  /// 0 = offen, 1 = aktiv, 2 = erledigt
  final int state;
  final int number;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 30,
        height: 30,
        margin: const EdgeInsets.only(top: 6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: state == 2 ? KColors.copper : (state == 1 ? KColors.text : KColors.surface),
          border: Border.all(color: state == 0 ? KColors.border : Colors.transparent, width: 1.5),
        ),
        alignment: Alignment.center,
        child: state == 2
            ? Icon(Icons.check, size: 18, color: KColors.onCopper)
            : Text('$number',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: state == 1 ? KColors.onText : KColors.muted,
                )),
      );
}

// ------------------------------------------------------------ Kreis-Timer

class _CircleTimer extends StatelessWidget {
  const _CircleTimer({required this.elapsed, required this.totalSec, required this.label, this.next, this.urgent = false, this.size = 280});
  final double elapsed;
  final int totalSec;
  final String label;
  final String? next;

  /// Die letzten Sekunden vor dem Wechsel werden hervorgehoben.
  final bool urgent;
  final double size;

  @override
  Widget build(BuildContext context) {
    final progress = totalSec > 0 ? (elapsed / totalSec).clamp(0.0, 1.0) : (elapsed % 60) / 60;
    return Semantics(
      label: totalSec > 0
          ? context.l10n.timerSemanticsOfTotal(Fmt.clock(elapsed), Fmt.clock(totalSec.toDouble()))
          : context.l10n.timerSemantics(Fmt.clock(elapsed)),
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(progress: progress, overtime: totalSec > 0 && elapsed > totalSec),
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(
                Fmt.clock(elapsed),
                style: TextStyle(fontSize: size * 0.2, fontWeight: FontWeight.w700, fontFeatures: tabular, height: 1),
              ),
              if (totalSec > 0)
                Text(
                  '/ ${Fmt.clock(totalSec.toDouble())}',
                  style: TextStyle(fontSize: size * 0.07, color: KColors.muted, fontFeatures: tabular),
                ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: size * 0.62),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: size * 0.06, fontWeight: FontWeight.w600, color: KColors.copper),
                ),
              ),
              if (next != null)
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: size * 0.6),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      next!,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: math.max(12, size * 0.045),
                        fontWeight: urgent ? FontWeight.w800 : FontWeight.w500,
                        color: urgent ? KColors.text : KColors.muted,
                        fontFeatures: tabular,
                      ),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.overtime});
  final double progress;
  final bool overtime;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.055;
    final rect = Offset(stroke / 2, stroke / 2) & Size(size.width - stroke, size.height - stroke);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = KColors.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        Paint()
          ..shader = SweepGradient(
            startAngle: -math.pi / 2,
            endAngle: math.pi * 1.5,
            colors: overtime ? [KColors.text, KColors.text] : [KColors.copperLight, KColors.copper],
            transform: const GradientRotation(-math.pi / 2),
          ).createShader(rect)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = stroke,
      );
      // Knopf am Ende des Bogens.
      final angle = -math.pi / 2 + math.pi * 2 * progress;
      final r = rect.width / 2;
      final c = rect.center + Offset(math.cos(angle) * r, math.sin(angle) * r);
      canvas.drawCircle(c, stroke * 0.75, Paint()..color = KColors.field);
      canvas.drawCircle(c, stroke * 0.45, Paint()..color = overtime ? KColors.text : KColors.copper);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress || old.overtime != overtime;
}

// ------------------------------------------------------------- Waage

class _WeightPanel extends ConsumerWidget {
  const _WeightPanel({required this.phases, required this.elapsed, required this.totalWater});
  final List<RecipePhase> phases;
  final double elapsed;
  final double totalWater;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = ref.watch(scaleProvider);
    final ctrl = ref.read(scaleProvider.notifier);
    final l = context.l10n;
    final target = phases.isEmpty ? totalWater : BrewMath.targetWaterAt(phases, elapsed);
    final idx = BrewMath.phaseIndexAt(phases, elapsed);
    final phaseTarget = phases.isEmpty
        ? totalWater
        : BrewMath.cumulativeTargets(phases)[idx.clamp(0, phases.length - 1)];

    Widget big(String value, String unit, {bool accent = true}) => Text.rich(
          TextSpan(children: [
            TextSpan(
              text: value,
              style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, color: accent ? KColors.copper : KColors.text),
            ),
            TextSpan(text: unit, style: TextStyle(fontSize: 16, color: KColors.muted)),
          ]),
          style: const TextStyle(fontFeatures: tabular),
        );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: KColors.background, borderRadius: KRadius.surfaceBr, border: Border.all(color: KColors.border)),
        child: Column(children: [
          if (scale.connected) ...[
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.timerWeight, style: TextStyle(fontSize: 12.5, color: KColors.muted)),
                  big(Fmt.num_(scale.grams, decimals: 1), ' g / ${Fmt.num_(phaseTarget, decimals: 0)} g'),
                ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(l.timerFlowRate, style: TextStyle(fontSize: 12.5, color: KColors.muted)),
                big(Fmt.num_(scale.flow, decimals: 1), ' g/s', accent: false),
              ]),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              const SvgIcon('assets/icons/scale.svg', size: 18),
              const SizedBox(width: 6),
              Expanded(child: Text(scale.deviceName ?? l.timerScale, style: TextStyle(fontSize: 12.5, color: KColors.muted))),
              TextButton(onPressed: ctrl.tare, child: Text(l.timerTare)),
              TextButton(onPressed: ctrl.disconnect, child: Text(l.timerDisconnect)),
            ]),
          ] else ...[
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.timerTargetWater, style: TextStyle(fontSize: 12.5, color: KColors.muted)),
                  big(Fmt.num_(target, decimals: 0), ' g / ${Fmt.num_(totalWater, decimals: 0)} g'),
                ]),
              ),
              if (phases.isNotEmpty && idx >= 0 && idx < phases.length)
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(l.timerPhaseTarget, style: TextStyle(fontSize: 12.5, color: KColors.muted)),
                  big(Fmt.num_(phaseTarget, decimals: 0), ' g', accent: false),
                ]),
            ]),
            const SizedBox(height: 8),
            if (scale.supported)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: scale.connecting ? null : ctrl.connect,
                  icon: SvgIcon('assets/icons/scale.svg', size: 18, color: KColors.copper),
                  label: Text(scale.connecting ? l.timerConnecting : l.timerConnectScale),
                ),
              )
            else
              Row(children: [
                Icon(Icons.bluetooth_disabled, size: 16, color: KColors.muted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l.timerManualMode,
                    style: TextStyle(fontSize: 12, color: KColors.muted),
                  ),
                ),
              ]),
            if (scale.error != null)
              Text(scale.error!, style: TextStyle(fontSize: 12, color: KColors.negative)),
          ],
        ]),
      ),
    );
  }
}

// ----------------------------------------------------------- Steuerung

class _Controls extends StatelessWidget {
  const _Controls({required this.running, required this.canReset, required this.onToggle, required this.onReset, this.onFinish});
  final bool running;
  final bool canReset;
  final VoidCallback onToggle;
  final VoidCallback onReset;
  final VoidCallback? onFinish;

  @override
  Widget build(BuildContext context) {
    final dark = FilledButton.styleFrom(
      backgroundColor: KColors.text,
      foregroundColor: KColors.onText,
      minimumSize: const Size(64, 56),
      shape: RoundedRectangleBorder(borderRadius: KRadius.surfaceBr),
    );
    final l = context.l10n;
    return Wrap(alignment: WrapAlignment.center, spacing: 12, runSpacing: 12, children: [
      FilledButton.icon(
        style: dark.copyWith(minimumSize: const WidgetStatePropertyAll(Size(150, 56))),
        onPressed: onToggle,
        icon: Icon(running ? Icons.pause : Icons.play_arrow, size: 28),
        label: Text(running ? l.timerPause : (canReset ? l.timerResume : l.timerStart), style: const TextStyle(fontSize: 17)),
      ),
      FilledButton(
        style: dark,
        onPressed: canReset ? onReset : null,
        child: Tooltip(message: l.timerReset, child: const Icon(Icons.replay, size: 26)),
      ),
      FilledButton.icon(
        style: dark.copyWith(minimumSize: const WidgetStatePropertyAll(Size(180, 56))),
        onPressed: onFinish,
        icon: const Icon(Icons.flag_outlined),
        label: Text(l.timerFinish, style: const TextStyle(fontSize: 15)),
      ),
    ]);
  }
}
