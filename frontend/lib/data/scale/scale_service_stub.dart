import 'scale_protocols.dart';
import 'scale_service.dart';

ScaleService createScaleService() => _UnsupportedScale();

class _UnsupportedScale implements ScaleService {
  @override
  bool get isSupported => false;
  @override
  bool get isConnected => false;
  @override
  String? get deviceName => null;
  @override
  Stream<ScaleReading> get readings => const Stream.empty();
  @override
  Future<void> connect() async => throw UnsupportedError('Web Bluetooth nicht verfügbar');
  @override
  Future<void> disconnect() async {}
}
