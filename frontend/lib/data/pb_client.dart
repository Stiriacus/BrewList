import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocketbase/pocketbase.dart';

import 'settings_store.dart';

/// Basis-URL zur Build-Zeit überschreibbar: `--dart-define=PB_URL=http://host:8090`.
const _pbUrlDefine = String.fromEnvironment('PB_URL');

String resolveServerUrl(String configured) {
  if (configured.trim().isNotEmpty) return configured.trim().replaceAll(RegExp(r'/+$'), '');
  if (_pbUrlDefine.isNotEmpty) return _pbUrlDefine;
  // Standard: gleiche Herkunft wie die Web-App, Nginx leitet /api an PocketBase.
  return Uri.base.origin;
}

final serverUrlProvider = Provider<String>(
  (ref) => resolveServerUrl(ref.watch(settingsProvider.select((s) => s.serverUrl))),
);

final pbProvider = Provider<PocketBase>((ref) {
  final url = ref.watch(serverUrlProvider);
  final prefs = ref.watch(sharedPrefsProvider);
  // Je Server getrennt merken, damit ein Token nie an einen fremden geht.
  final key = 'brewlist.auth.$url';
  final pb = PocketBase(
    url,
    authStore: AsyncAuthStore(
      initial: prefs.getString(key),
      save: (data) => prefs.setString(key, data),
      clear: () => prefs.remove(key),
    ),
  );
  ref.onDispose(() => pb.realtime.unsubscribe());
  return pb;
});

/// Datei-URL einer PocketBase-Datei (optional mit Thumbnail).
String fileUrl(String base, String collectionId, String recordId, String filename, {String? thumb}) {
  if (filename.isEmpty || collectionId.isEmpty || recordId.isEmpty) return '';
  final t = thumb == null ? '' : '?thumb=$thumb';
  return '$base/api/files/$collectionId/$recordId/${Uri.encodeComponent(filename)}$t';
}

/// Verbindungsstatus (für Statusanzeige in den Einstellungen).
final serverHealthProvider = FutureProvider.autoDispose<bool>((ref) async {
  final pb = ref.watch(pbProvider);
  try {
    await pb.health.check().timeout(const Duration(seconds: 5));
    return true;
  } catch (_) {
    return false;
  }
});

/// Lokaler Reload-Bus: nach eigenen Änderungen sofort neu laden, auch wenn
/// Realtime (SSE) über den Proxy nicht verfügbar ist.
final _reloadBus = StreamController<String>.broadcast();
void requestReload(String collection) => _reloadBus.add(collection);

/// Liefert eine Collection als Stream: einmal komplett laden, danach bei jedem
/// Realtime-Event (gebündelt) neu laden. So bleiben alle Geräte synchron.
Stream<List<T>> watchCollection<T>(
  PocketBase pb,
  String collection,
  T Function(Map<String, dynamic>) fromJson, {
  String? sort,
}) {
  late StreamController<List<T>> controller;
  UnsubscribeFunc? unsubscribe;
  StreamSubscription<String>? busSub;
  Timer? debounce;
  var closed = false;

  Future<void> load() async {
    try {
      final records = await pb.collection(collection).getFullList(sort: sort, batch: 500);
      if (!closed) controller.add([for (final r in records) fromJson(r.toJson())]);
    } catch (e, st) {
      if (!closed) controller.addError(e, st);
    }
  }

  controller = StreamController<List<T>>(
    onListen: () async {
      busSub = _reloadBus.stream.where((c) => c == collection).listen((_) {
        debounce?.cancel();
        debounce = Timer(const Duration(milliseconds: 60), load);
      });
      await load();
      try {
        unsubscribe = await pb.collection(collection).subscribe('*', (_) {
          debounce?.cancel();
          debounce = Timer(const Duration(milliseconds: 150), load);
        });
      } catch (_) {
        // Realtime ist optional – ohne SSE funktioniert die App weiter,
        // Änderungen anderer Geräte erscheinen dann erst nach Neuladen.
      }
    },
    onCancel: () async {
      closed = true;
      debounce?.cancel();
      await busSub?.cancel();
      try {
        await unsubscribe?.call();
      } catch (_) {}
    },
  );
  return controller.stream;
}
