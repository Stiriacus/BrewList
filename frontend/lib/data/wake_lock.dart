import 'wake_lock_stub.dart' if (dart.library.js_interop) 'wake_lock_web.dart' as impl;

/// Hält den Bildschirm während des Brühens wach (Screen Wake Lock API).
/// Auf Plattformen/Browsern ohne Unterstützung passiert einfach nichts.
abstract final class WakeLock {
  static Future<void> enable() => impl.enable();
  static Future<void> disable() => impl.disable();
}
