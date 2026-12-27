import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import '../l10n/l10n.dart';

@JS('navigator')
external JSObject get _navigator;

extension type _Geo(JSObject _) implements JSObject {
  external void getCurrentPosition(JSFunction success, JSFunction error, JSObject options);
}

extension type _Position(JSObject _) implements JSObject {
  external _Coords get coords;
}

extension type _Coords(JSObject _) implements JSObject {
  external double get latitude;
  external double get longitude;
}

bool isSupported() => _navigator.has('geolocation');

Future<(double, double)> currentPosition() {
  final c = Completer<(double, double)>();
  if (!isSupported()) return Future.error(UnsupportedError(l10n.dataLocationNotSupported));
  _Geo(_navigator['geolocation'] as JSObject).getCurrentPosition(
    ((_Position p) => c.complete((p.coords.latitude, p.coords.longitude))).toJS,
    ((JSObject e) => c.completeError((e['message'] as JSString?)?.toDart ?? l10n.dataLocationDenied)).toJS,
    {'timeout': 10000, 'maximumAge': 600000}.jsify() as JSObject,
  );
  return c.future;
}
