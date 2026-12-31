import 'package:web/web.dart' as web;

web.AudioContext? _ctx;

void unlock() {
  try {
    final ctx = _ctx ??= web.AudioContext();
    if (ctx.state != 'running') ctx.resume();
  } catch (_) {
    // Kein Web Audio – dann eben ohne Ton.
  }
}

void play(List<(double, double)> notes) {
  final ctx = _ctx;
  if (ctx == null) return;
  try {
    if (ctx.state != 'running') ctx.resume();
    var at = ctx.currentTime + 0.01;
    for (final (freq, sec) in notes) {
      final osc = ctx.createOscillator()..frequency.value = freq;
      final gain = ctx.createGain();
      // Weich ein- und ausblenden, sonst knackt es.
      gain.gain.setValueAtTime(0.0001, at);
      gain.gain.exponentialRampToValueAtTime(0.35, at + 0.015);
      gain.gain.exponentialRampToValueAtTime(0.0001, at + sec);
      osc.connect(gain);
      gain.connect(ctx.destination);
      osc.start(at);
      osc.stop(at + sec + 0.02);
      at += sec + 0.04;
    }
  } catch (_) {
    // Ton ist nur Beiwerk, der Timer läuft weiter.
  }
}
