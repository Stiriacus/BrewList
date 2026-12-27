import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import 'scale_protocols.dart';
import 'scale_service_stub.dart' if (dart.library.js_interop) 'scale_service_web.dart' as impl;

/// Bluetooth-Waage hinter einem Interface mit [isSupported]: Browser ohne
/// Web Bluetooth (Safari/iPadOS, Firefox) bekommen automatisch den manuellen Modus.
abstract class ScaleService {
  bool get isSupported;
  bool get isConnected;
  String? get deviceName;
  Stream<ScaleReading> get readings;

  /// Öffnet den Browser-Dialog zur Geräteauswahl und verbindet.
  Future<void> connect();
  Future<void> disconnect();
}

/// Software-Tara: zieht den Gewichtswert zum Zeitpunkt des Tarierens ab.
class ScaleController extends Notifier<ScaleState> {
  StreamSubscription<ScaleReading>? _sub;
  double _offset = 0;
  final _history = <ScaleReading>[];

  ScaleService get _service => ref.read(scaleServiceProvider);

  @override
  ScaleState build() {
    ref.onDispose(() => _sub?.cancel());
    return ScaleState(supported: ref.read(scaleServiceProvider).isSupported);
  }

  Future<void> connect() async {
    state = state.copyWith(connecting: true, error: () => null);
    try {
      await _service.connect();
      await _sub?.cancel();
      _sub = _service.readings.listen(_onReading, onDone: _onDisconnected);
      state = state.copyWith(connecting: false, connected: true, deviceName: _service.deviceName);
    } catch (e) {
      state = state.copyWith(connecting: false, connected: false, error: () => _friendly(e));
    }
  }

  Future<void> disconnect() async {
    await _sub?.cancel();
    await _service.disconnect();
    _onDisconnected();
  }

  void tare() {
    _offset += state.grams;
    _history.clear();
    state = state.copyWith(grams: 0, flow: 0);
  }

  void _onReading(ScaleReading r) {
    final g = r.grams - _offset;
    _history.add(ScaleReading(g, r.at));
    final cutoff = r.at.subtract(const Duration(seconds: 5));
    _history.removeWhere((e) => e.at.isBefore(cutoff));
    state = state.copyWith(grams: g, flow: flowRate(_history));
  }

  void _onDisconnected() {
    state = state.copyWith(connected: false, grams: 0, flow: 0);
  }

  String _friendly(Object e) {
    final s = e.toString();
    if (s.contains('NotFoundError') || s.contains('cancel')) return l10n.dataScaleNoneSelected;
    if (s.contains('SecurityError')) return l10n.dataScaleNeedsHttps;
    return l10n.dataScaleConnectFailed(s);
  }
}

class ScaleState {
  const ScaleState({
    this.supported = false,
    this.connected = false,
    this.connecting = false,
    this.deviceName,
    this.grams = 0,
    this.flow = 0,
    this.error,
  });

  final bool supported;
  final bool connected;
  final bool connecting;
  final String? deviceName;
  final double grams;
  final double flow;
  final String? error;

  ScaleState copyWith({
    bool? connected,
    bool? connecting,
    String? deviceName,
    double? grams,
    double? flow,
    String? Function()? error,
  }) =>
      ScaleState(
        supported: supported,
        connected: connected ?? this.connected,
        connecting: connecting ?? this.connecting,
        deviceName: deviceName ?? this.deviceName,
        grams: grams ?? this.grams,
        flow: flow ?? this.flow,
        error: error != null ? error() : this.error,
      );
}

final scaleServiceProvider = Provider<ScaleService>((ref) => impl.createScaleService());

final scaleProvider = NotifierProvider<ScaleController, ScaleState>(ScaleController.new);
