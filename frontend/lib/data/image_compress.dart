import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:image/image.dart' as img;

import 'repository.dart';

/// Öffnet die Dateiauswahl (auf Smartphones inkl. Kamera) und komprimiert das
/// Bild clientseitig auf max. [maxWidth] px Breite als JPEG.
Future<UploadImage?> pickAndCompressImage({int maxWidth = 1200, int quality = 82}) async {
  final files = await FilePicker.pickFiles(type: FileType.image);
  final file = files.firstOrNull;
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  final out = compressImage(bytes, maxWidth: maxWidth, quality: quality);
  final base = file.name.replaceFirst(RegExp(r'\.[^.]+$'), '');
  return UploadImage(out ?? bytes, out == null ? file.name : '$base.jpg');
}

/// Gibt `null` zurück, wenn das Bild nicht dekodiert werden kann.
Uint8List? compressImage(Uint8List bytes, {int maxWidth = 1200, int quality = 82}) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;
  final oriented = img.bakeOrientation(decoded);
  final resized = oriented.width > maxWidth ? img.copyResize(oriented, width: maxWidth) : oriented;
  return Uint8List.fromList(img.encodeJpg(resized, quality: quality));
}
