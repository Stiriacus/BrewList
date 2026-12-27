import 'dart:typed_data';

/// Unterstützte Bluetooth-Waagen-Protokolle (reine Dart-Parser, testbar).
///
/// Die UUIDs sind in Web-Bluetooth-Schreibweise (128 Bit, Kleinbuchstaben).
class ScaleProtocol {
  const ScaleProtocol({
    required this.name,
    required this.service,
    required this.characteristic,
    required this.parse,
    this.namePrefixes = const [],
  });

  final String name;
  final String service;
  final String characteristic;
  final List<String> namePrefixes;

  /// Wandelt ein Notification-Paket in Gramm um (`null` = kein Gewichtspaket).
  final double? Function(Uint8List data) parse;

  static String uuid16(int short) =>
      '0000${short.toRadixString(16).padLeft(4, '0')}-0000-1000-8000-00805f9b34fb';

  static final all = <ScaleProtocol>[
    ScaleProtocol(
      name: 'Decent Scale',
      service: uuid16(0xfff0),
      characteristic: uuid16(0xfff4),
      namePrefixes: const ['Decent'],
      parse: parseDecent,
    ),
    ScaleProtocol(
      name: 'Felicita',
      service: uuid16(0xffe0),
      characteristic: uuid16(0xffe1),
      namePrefixes: const ['FELICITA'],
      parse: parseFelicita,
    ),
    ScaleProtocol(
      name: 'Bluetooth Weight Scale (Standard)',
      service: uuid16(0x181d),
      characteristic: uuid16(0x2a9d),
      parse: parseWeightScaleService,
    ),
  ];
}

/// Decent Scale: `03 CE [int16 BE Gewicht×10] …`.
double? parseDecent(Uint8List d) {
  if (d.length < 4 || d[0] != 0x03) return null;
  if (d[1] != 0xCE && d[1] != 0xCA) return null;
  final raw = ByteData.sublistView(d, 2, 4).getInt16(0, Endian.big);
  return raw / 10.0;
}

/// Felicita: ASCII-Paket, Byte 2 = Vorzeichen, Bytes 3–8 = Gewicht×100.
double? parseFelicita(Uint8List d) {
  if (d.length < 9) return null;
  final digits = String.fromCharCodes(d.sublist(3, 9));
  final v = int.tryParse(digits.trim());
  if (v == null) return null;
  final sign = d[2] == 0x2D ? -1 : 1; // '-'
  return sign * v / 100.0;
}

/// Bluetooth SIG Weight Measurement (0x2A9D): Flags + uint16 LE.
/// SI: Auflösung 5 g, Imperial: 0,01 lb.
double? parseWeightScaleService(Uint8List d) {
  if (d.length < 3) return null;
  final flags = d[0];
  final raw = ByteData.sublistView(d, 1, 3).getUint16(0, Endian.little);
  final imperial = flags & 0x01 == 1;
  return imperial ? raw * 0.01 * 453.59237 : raw * 5.0;
}

/// Ein Messwert der Waage.
class ScaleReading {
  const ScaleReading(this.grams, this.at);
  final double grams;
  final DateTime at;
}

/// Durchflussrate in g/s über ein gleitendes Zeitfenster (Standard 2 s).
double flowRate(List<ScaleReading> readings, {Duration window = const Duration(seconds: 2)}) {
  if (readings.length < 2) return 0;
  final last = readings.last;
  final from = last.at.subtract(window);
  final first = readings.firstWhere((r) => !r.at.isBefore(from), orElse: () => readings.first);
  final dt = last.at.difference(first.at).inMilliseconds / 1000.0;
  if (dt <= 0) return 0;
  final rate = (last.grams - first.grams) / dt;
  return rate < 0 ? 0 : rate;
}
