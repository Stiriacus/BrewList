import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:pocketbase/pocketbase.dart';

import 'pb_client.dart';

/// Ein Foto im Backup, abgelegt unter `images/<collection>/<id>/<datei>`.
class BackupImage {
  const BackupImage(this.collection, this.recordId, this.filename, this.bytes);
  final String collection;
  final String recordId;
  final String filename;
  final Uint8List bytes;
}

/// Inhalt einer Backup-Datei: Daten und Fotos.
class BackupContent {
  const BackupContent(this.data, this.images);
  final Map<String, dynamic> data;
  final List<BackupImage> images;

  static const _dataFile = 'backup.json';

  int count(String collection) => (data[collection] as List?)?.length ?? 0;

  Uint8List toZip() {
    final a = Archive()..add(ArchiveFile.string(_dataFile, const JsonEncoder.withIndent('  ').convert(data)));
    for (final i in images) {
      // JPEG/PNG/WebP sind schon komprimiert.
      a.add(ArchiveFile.noCompress('images/${i.collection}/${i.recordId}/${i.filename}', i.bytes.length, i.bytes));
    }
    return ZipEncoder().encodeBytes(a);
  }

  /// Liest ein ZIP-Backup oder eine reine JSON-Datei (auch von Version 1.0).
  /// Wirft [FormatException], wenn es kein BrewList-Backup ist.
  factory BackupContent.parse(Uint8List bytes) {
    final isZip = bytes.length > 4 && bytes[0] == 0x50 && bytes[1] == 0x4B;
    Archive? zip;
    List<int> json = bytes;
    if (isZip) {
      zip = ZipDecoder().decodeBytes(bytes);
      json = zip.find(_dataFile)?.readBytes() ?? const [];
    }
    final data = jsonDecode(utf8.decode(json).replaceFirst('\uFEFF', ''));
    if (data is! Map<String, dynamic> || data['app'] != 'BrewList' || data['coffees'] is! List) {
      throw const FormatException('not a BrewList backup');
    }
    return BackupContent(data, [
      for (final f in zip?.files ?? const <ArchiveFile>[])
        if (f.name.split('/') case ['images', final collection, final id, final name] when f.isFile)
          BackupImage(collection, id, name, f.readBytes() ?? Uint8List(0)),
    ]);
  }
}

class BackupResult {
  const BackupResult({required this.imported, required this.failedImages});
  final int imported;
  final int failedImages;
}

final backupServiceProvider = Provider<BackupService>((ref) => BackupService(ref));

class BackupService {
  BackupService(this._ref);
  final Ref _ref;

  static const _withImages = ['coffees', 'roasters'];

  PocketBase get _pb => _ref.read(pbProvider);

  /// Alle Daten samt Fotos. Bricht ab, wenn ein Foto nicht geladen werden
  /// kann – ein Backup, dem still etwas fehlt, wäre wertlos.
  Future<BackupContent> create() async {
    final data = await _pb.send<Map<String, dynamic>>('/api/brewlist/export');
    final base = _ref.read(serverUrlProvider);
    final images = <BackupImage>[];
    for (final col in _withImages) {
      for (final r in (data[col] as List).cast<Map<String, dynamic>>()) {
        final name = r['image'] as String? ?? '';
        if (name.isEmpty) continue;
        final res = await http.get(Uri.parse(fileUrl(base, col, r['id'] as String, name)));
        if (res.statusCode != 200) throw Exception('$name: HTTP ${res.statusCode}');
        images.add(BackupImage(col, r['id'] as String, name, res.bodyBytes));
      }
    }
    return BackupContent(data, images);
  }

  /// Spielt Daten in einer Transaktion ein und lädt danach fehlende Fotos hoch.
  Future<BackupResult> restore(BackupContent backup, {required bool replace}) async {
    final res = await _pb.send<Map<String, dynamic>>(
      '/api/brewlist/import',
      method: 'POST',
      query: {'mode': replace ? 'replace' : 'merge'},
      body: backup.data,
    );
    var failed = 0;
    for (final i in backup.images) {
      if (!_withImages.contains(i.collection)) continue;
      try {
        final rec = await _pb.collection(i.collection).getOne(i.recordId);
        if (rec.getStringValue('image') == i.filename) continue;
        await _pb.collection(i.collection).update(i.recordId, files: [
          http.MultipartFile.fromBytes('image', i.bytes, filename: i.filename),
        ]);
      } catch (_) {
        failed++;
      }
    }
    final imported = (res['imported'] as Map).cast<String, dynamic>();
    imported.keys.forEach(requestReload);
    return BackupResult(imported: imported.values.fold(0, (s, n) => s + (n as num).toInt()), failedImages: failed);
  }
}
