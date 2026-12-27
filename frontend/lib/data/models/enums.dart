/// Enums mit stabilen API-Werten (PocketBase) und übersetzten Bezeichnungen.
library;

import '../../l10n/l10n.dart';

enum BrewMethod {
  v60('v60', 'assets/icons/v60.svg'),
  espresso('espresso', 'assets/icons/espresso.svg'),
  aeropress('aeropress', 'assets/icons/aeropress.svg'),
  chemex('chemex', 'assets/icons/chemex.svg'),
  frenchPress('french_press', 'assets/icons/french_press.svg'),
  vollautomat('vollautomat', 'assets/icons/vollautomat.svg'),
  other('other', 'assets/icons/other.svg');

  const BrewMethod(this.api, this.icon);
  final String api;
  final String icon;

  /// Bezeichnung in der aktuellen Sprache (Produktnamen bleiben unübersetzt).
  String get label => switch (this) {
        v60 => 'V60',
        espresso => 'Espresso',
        aeropress => 'AeroPress',
        chemex => 'Chemex',
        frenchPress => 'French Press',
        vollautomat => l10n.dataMethodVollautomat,
        other => l10n.dataMethodOther,
      };

  bool get isEspresso => this == espresso || this == vollautomat;

  static BrewMethod fromApi(String? v) =>
      values.firstWhere((e) => e.api == v, orElse: () => other);
}

enum Process {
  washed('washed'),
  natural('natural'),
  honey('honey'),
  anaerobic('anaerobic'),
  other('other');

  const Process(this.api);
  final String api;

  String get label => switch (this) {
        washed => l10n.dataProcessWashed,
        natural => l10n.dataProcessNatural,
        honey => l10n.dataProcessHoney,
        anaerobic => l10n.dataProcessAnaerobic,
        other => l10n.dataProcessOther,
      };

  static Process? fromApi(String? v) {
    if (v == null || v.isEmpty) return null;
    final n = v.toLowerCase();
    for (final e in values) {
      if (e.api == n || e.label.toLowerCase() == n) return e;
    }
    if (n.contains('wash') || n.contains('gewasch')) return washed;
    if (n.contains('natur') || n.contains('dry')) return natural;
    if (n.contains('honey') || n.contains('pulped')) return honey;
    if (n.contains('anaer')) return anaerobic;
    return other;
  }
}

enum RoastLevel {
  light('light'),
  medium('medium'),
  dark('dark'),
  omni('omni');

  const RoastLevel(this.api);
  final String api;

  String get label => switch (this) {
        light => l10n.dataRoastLight,
        medium => l10n.dataRoastMedium,
        dark => l10n.dataRoastDark,
        omni => l10n.dataRoastOmni,
      };

  String get longLabel => switch (this) {
        light => l10n.dataRoastLightLong,
        medium => l10n.dataRoastMediumLong,
        dark => l10n.dataRoastDarkLong,
        omni => l10n.dataRoastOmniLong,
      };

  static RoastLevel? fromApi(String? v) {
    if (v == null || v.isEmpty) return null;
    final n = v.toLowerCase();
    for (final e in values) {
      if (e.api == n || e.label.toLowerCase() == n) return e;
    }
    if (n.contains('light') || n.contains('hell')) return light;
    if (n.contains('dark') || n.contains('dunkel')) return dark;
    if (n.contains('omni')) return omni;
    if (n.contains('med') || n.contains('mittel')) return medium;
    return null;
  }
}

enum CoffeeStatus {
  active('active'),
  stock('stock'),
  empty('empty');

  const CoffeeStatus(this.api);
  final String api;

  String get label => switch (this) {
        active => l10n.dataStatusActive,
        stock => l10n.dataStatusStock,
        empty => l10n.dataStatusEmpty,
      };

  static CoffeeStatus fromApi(String? v) =>
      values.firstWhere((e) => e.api == v, orElse: () => active);
}
