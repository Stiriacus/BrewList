import 'package:intl/intl.dart';

/// Formatierung für Deutsch (de_DE): Komma als Dezimaltrenner, € nachgestellt.
abstract final class Fmt {
  static final _eur = NumberFormat.currency(locale: 'de_DE', symbol: '€');
  static final _date = DateFormat('dd.MM.yyyy', 'de_DE');
  static final _dateShort = DateFormat('dd.MM.', 'de_DE');
  static final _dateTime = DateFormat('dd.MM.yyyy, HH:mm', 'de_DE');
  static final _weekdayTime = DateFormat('EEE, dd.MM. · HH:mm', 'de_DE');
  static final _time = DateFormat('HH:mm', 'de_DE');

  static String eur(num? v) => v == null ? '–' : _eur.format(v);

  /// Zahl mit maximal [decimals] Nachkommastellen, ohne überflüssige Nullen.
  static String num_(num? v, {int decimals = 1}) {
    if (v == null) return '–';
    final f = NumberFormat.decimalPatternDigits(locale: 'de_DE', decimalDigits: decimals);
    var s = f.format(v);
    if (s.contains(',')) {
      s = s.replaceFirst(RegExp(r',?0+$'), '');
    }
    return s;
  }

  static String grams(num? v, {int decimals = 1}) => v == null ? '–' : '${num_(v, decimals: decimals)} g';

  static String kg(num grams) =>
      grams >= 1000 ? '${num_(grams / 1000, decimals: 2)} kg' : '${num_(grams, decimals: 0)} g';

  static String temp(num? v) => v == null || v == 0 ? '–' : '${num_(v, decimals: 1)} °C';

  /// Sekunden → `2:45`.
  static String duration(int? sec) {
    if (sec == null) return '–';
    final m = sec ~/ 60;
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  static String clock(double sec) {
    final total = sec.floor();
    final m = (total ~/ 60).toString().padLeft(2, '0');
    final s = (total % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  static String date(DateTime? d) => d == null ? '–' : _date.format(d);
  static String dateShort(DateTime d) => _dateShort.format(d);
  static String dateTime(DateTime d) => _dateTime.format(d);
  static String weekdayTime(DateTime d) => _weekdayTime.format(d);
  static String time(DateTime d) => _time.format(d);

  /// Tolerantes Parsen deutscher und englischer Zahleneingaben.
  static double? parse(String? text) {
    if (text == null) return null;
    var t = text.trim().replaceAll(RegExp(r'[^0-9,.\-]'), '');
    if (t.isEmpty) return null;
    if (t.contains(',') && t.contains('.')) {
      // 1.234,5 → 1234.5
      t = t.replaceAll('.', '').replaceAll(',', '.');
    } else {
      t = t.replaceAll(',', '.');
    }
    return double.tryParse(t);
  }
}
