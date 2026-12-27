import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'geolocation_stub.dart' if (dart.library.js_interop) 'geolocation_web.dart' as impl;

/// Browser-Standort (nur nach Freigabe durch den Nutzer).
class UserLocation {
  const UserLocation(this.latitude, this.longitude);
  final double latitude;
  final double longitude;
}

class LocationNotifier extends Notifier<UserLocation?> {
  @override
  UserLocation? build() => null;

  bool get isSupported => impl.isSupported();

  Future<String?> request() async {
    try {
      final r = await impl.currentPosition();
      state = UserLocation(r.$1, r.$2);
      return null;
    } catch (e) {
      return 'Standort nicht verfügbar: $e';
    }
  }
}

final userLocationProvider = NotifierProvider<LocationNotifier, UserLocation?>(LocationNotifier.new);
