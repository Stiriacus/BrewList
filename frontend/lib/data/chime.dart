import 'chime_stub.dart' if (dart.library.js_interop) 'chime_web.dart' as impl;

/// Kurze Signaltöne für den Brüh-Assistenten (Web Audio, ohne Audiodateien).
abstract final class Chime {
  /// Muss aus einem Tippen/Klick heraus aufgerufen werden: Browser (vor allem
  /// iOS Safari) geben Ton erst nach einer Nutzeraktion frei.
  static void unlock() => impl.unlock();

  /// Spielt Töne nacheinander: (Frequenz in Hz, Dauer in Sekunden).
  static void play(List<(double, double)> notes) => impl.play(notes);
}
