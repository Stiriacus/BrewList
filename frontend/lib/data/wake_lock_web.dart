import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('navigator')
external JSObject get _navigator;

extension type _WakeLock(JSObject _) implements JSObject {
  external JSPromise<_Sentinel> request(String type);
}

extension type _Sentinel(JSObject _) implements JSObject {
  external JSPromise<JSAny?> release();
}

_Sentinel? _sentinel;

Future<void> enable() async {
  if (_sentinel != null || !_navigator.has('wakeLock')) return;
  try {
    _sentinel = await _WakeLock(_navigator['wakeLock'] as JSObject).request('screen').toDart;
  } catch (_) {
    // Nicht erlaubt (z. B. Tab im Hintergrund) – ignorieren.
  }
}

Future<void> disable() async {
  final s = _sentinel;
  _sentinel = null;
  try {
    await s?.release().toDart;
  } catch (_) {}
}
