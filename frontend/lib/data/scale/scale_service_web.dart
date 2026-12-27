import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'scale_protocols.dart';
import 'scale_service.dart';

ScaleService createScaleService() => WebBluetoothScale();

@JS('navigator')
external JSObject get _navigator;

extension type _Bluetooth(JSObject _) implements JSObject {
  external JSPromise<_Device> requestDevice(JSObject options);
}

extension type _Device(JSObject _) implements JSObject, _EventTarget {
  external String? get name;
  external _Gatt get gatt;
}

extension type _Gatt(JSObject _) implements JSObject {
  external bool get connected;
  external JSPromise<_Gatt> connect();
  external void disconnect();
  external JSPromise<_Service> getPrimaryService(String uuid);
}

extension type _Service(JSObject _) implements JSObject {
  external JSPromise<_Characteristic> getCharacteristic(String uuid);
}

extension type _Characteristic(JSObject _) implements JSObject, _EventTarget {
  external JSPromise<_Characteristic> startNotifications();
  external JSDataView? get value;
}

extension type _EventTarget(JSObject _) implements JSObject {
  external void addEventListener(String type, JSFunction listener);
}

/// Web-Bluetooth-Implementierung (Chrome/Edge auf Desktop und Android).
class WebBluetoothScale implements ScaleService {
  _Device? _device;
  StreamController<ScaleReading>? _controller;

  @override
  bool get isSupported => _navigator.has('bluetooth');

  @override
  bool get isConnected => _device?.gatt.connected ?? false;

  @override
  String? get deviceName => _device?.name;

  @override
  Stream<ScaleReading> get readings => _controller?.stream ?? const Stream.empty();

  @override
  Future<void> connect() async {
    if (!isSupported) throw UnsupportedError('Web Bluetooth nicht verfügbar');
    final bt = _Bluetooth(_navigator['bluetooth'] as JSObject);
    final protocols = ScaleProtocol.all;

    final filters = <JSObject>[
      for (final p in protocols) {'services': [p.service]}.jsify() as JSObject,
      for (final p in protocols)
        for (final prefix in p.namePrefixes) {'namePrefix': prefix}.jsify() as JSObject,
    ];
    final options = {
      'filters': filters,
      'optionalServices': [for (final p in protocols) p.service],
    }.jsify() as JSObject;

    final device = await bt.requestDevice(options).toDart;
    final server = await device.gatt.connect().toDart;

    for (final p in protocols) {
      try {
        final service = await server.getPrimaryService(p.service).toDart;
        final ch = await service.getCharacteristic(p.characteristic).toDart;
        await _controller?.close();
        final controller = _controller = StreamController<ScaleReading>.broadcast();
        ch.addEventListener(
          'characteristicvaluechanged',
          ((JSObject _) {
            final view = ch.value;
            if (view == null) return;
            final bytes = view.toDart.buffer.asUint8List(view.toDart.offsetInBytes, view.toDart.lengthInBytes);
            final g = p.parse(Uint8List.fromList(bytes));
            if (g != null && !controller.isClosed) controller.add(ScaleReading(g, DateTime.now()));
          }).toJS,
        );
        device.addEventListener(
          'gattserverdisconnected',
          ((JSObject _) {
            controller.close();
          }).toJS,
        );
        await ch.startNotifications().toDart;
        _device = device;
        return;
      } catch (_) {
        // Nächstes Protokoll probieren.
      }
    }
    device.gatt.disconnect();
    throw StateError('Waage verbunden, aber kein unterstütztes Protokoll gefunden.');
  }

  @override
  Future<void> disconnect() async {
    _device?.gatt.disconnect();
    await _controller?.close();
    _controller = null;
    _device = null;
  }
}
