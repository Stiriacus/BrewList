/// Enums mit stabilen API-Werten (PocketBase) und deutschen Bezeichnungen.
library;

enum BrewMethod {
  v60('v60', 'V60', 'assets/icons/v60.svg'),
  espresso('espresso', 'Espresso', 'assets/icons/espresso.svg'),
  aeropress('aeropress', 'AeroPress', 'assets/icons/aeropress.svg'),
  chemex('chemex', 'Chemex', 'assets/icons/chemex.svg'),
  frenchPress('french_press', 'French Press', 'assets/icons/french_press.svg'),
  vollautomat('vollautomat', 'Vollautomat', 'assets/icons/vollautomat.svg'),
  other('other', 'Andere', 'assets/icons/other.svg');

  const BrewMethod(this.api, this.label, this.icon);
  final String api;
  final String label;
  final String icon;

  bool get isEspresso => this == espresso || this == vollautomat;

  static BrewMethod fromApi(String? v) =>
      values.firstWhere((e) => e.api == v, orElse: () => other);
}

enum Process {
  washed('washed', 'Gewaschen'),
  natural('natural', 'Natural'),
  honey('honey', 'Honey'),
  anaerobic('anaerobic', 'Anaerob'),
  other('other', 'Andere');

  const Process(this.api, this.label);
  final String api;
  final String label;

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
  light('light', 'Hell'),
  medium('medium', 'Mittel'),
  dark('dark', 'Dunkel'),
  omni('omni', 'Omni');

  const RoastLevel(this.api, this.label);
  final String api;
  final String label;

  String get longLabel => switch (this) {
        light => 'Helle Röstung',
        medium => 'Mittlere Röstung',
        dark => 'Dunkle Röstung',
        omni => 'Omni-Röstung',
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
  active('active', 'Geöffnet'),
  stock('stock', 'Vorrat'),
  empty('empty', 'Aufgebraucht');

  const CoffeeStatus(this.api, this.label);
  final String api;
  final String label;

  static CoffeeStatus fromApi(String? v) =>
      values.firstWhere((e) => e.api == v, orElse: () => active);
}
