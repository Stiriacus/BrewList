import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocketbase/pocketbase.dart';

import 'pb_client.dart';

/// Zugriff auf den Server: offen (kein Passwort gesetzt), angemeldet oder
/// Anmeldung nötig.
enum Access { open, loggedIn, loginRequired }

final accessProvider = AsyncNotifierProvider<AccessNotifier, Access>(AccessNotifier.new);

class AccessNotifier extends AsyncNotifier<Access> {
  static const _collection = 'app_users';
  static const _identity = 'brewlist';

  PocketBase get _pb => ref.read(pbProvider);

  @override
  Future<Access> build() => _check(ref.watch(pbProvider));

  Future<Access> _check(PocketBase pb) async {
    final Map<String, dynamic> info;
    try {
      info = await pb.send<Map<String, dynamic>>('/api/brewlist/info').timeout(const Duration(seconds: 8));
    } catch (_) {
      // Server nicht erreichbar oder älter als die App: Die Seiten selbst
      // zeigen den Verbindungsfehler an.
      return pb.authStore.isValid ? Access.loggedIn : Access.open;
    }
    if (info['login_required'] != true) return Access.open;
    if (info['authenticated'] != true) {
      pb.authStore.clear();
      return Access.loginRequired;
    }
    // Sitzung verlängern, damit regelmäßig genutzte Geräte angemeldet bleiben.
    pb.collection(_collection).authRefresh().ignore();
    return Access.loggedIn;
  }

  /// Erneut prüfen, ohne die Oberfläche auszublenden (z. B. nach Rückkehr in
  /// die App: Das Passwort könnte inzwischen geändert worden sein).
  Future<void> recheck() async {
    final next = await _check(_pb);
    if (ref.mounted && state.value != next) state = AsyncData(next);
  }

  /// Wirft [ClientException] bei falschem Passwort oder zu vielen Versuchen.
  Future<void> login(String password) async {
    await _pb.collection(_collection).authWithPassword(_identity, password);
    state = const AsyncData(Access.loggedIn);
  }

  void logout() {
    _pb.authStore.clear();
    state = const AsyncData(Access.loginRequired);
  }
}
