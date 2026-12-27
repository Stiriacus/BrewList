import 'package:intl/intl.dart';

import '../l10n/l10n.dart';

/// Formatierung passend zur gewählten Sprache: Deutsch mit Dezimalkomma und
/// nachgestelltem €, Englisch mit Dezimalpunkt und vorangestelltem €.
abstract final class Fmt {
  static String? _tag;
  static late NumberFormat _eur;
  static late DateFormat _date, _dateShort, _dateTime, _weekdayTime, _time;

  /// Formatierer bei Sprachwechsel neu anlegen.
  static void _ensure() {
    final tag = intlLocaleTag;
    if (tag == _tag) return;
    _tag = tag;
    final de = tag == 'de_DE';
    _eur = NumberFormat.currency(locale: tag, symbol: '€');
    _date = DateFormat(de ? 'dd.MM.yyyy' : 'MM/dd/yyyy', tag);
    _dateShort = DateFormat(de ? 'dd.MM.' : 'MM/dd', tag);
    _dateTime = DateFormat(de ? 'dd.MM.yyyy, HH:mm' : 'MM/dd/yyyy, h:mm a', tag);
    _weekdayTime = DateFormat(de ? 'EEE, dd.MM. · HH:mm' : 'EEE, MM/dd · h:mm a', tag);
    _time = DateFormat(de ? 'HH:mm' : 'h:mm a', tag);
  }

  static String eur(num? v) {
    if (v == null) return '–';
    _ensure();
    return _eur.format(v);
  }

  /// Zahl mit maximal [decimals] Nachkommastellen, ohne überflüssige Nullen.
  static String num_(num? v, {int decimals = 1}) {
    if (v == null) return '–';
    final sep = usesDecimalComma ? ',' : '.';
    final f = NumberFormat.decimalPatternDigits(locale: intlLocaleTag, decimalDigits: decimals);
    var s = f.format(v);
    if (s.contains(sep)) {
      s = s.replaceFirst(RegExp('${RegExp.escape(sep)}?0+\$'), '');
    }
    return s;
  }

  /// Dezimalzahl ohne Tausendertrenner (für Ratio-Labels und CSV).
  static String plain(num v, {int decimals = 1}) {
    var s = v.toStringAsFixed(decimals);
    if (s.contains('.')) s = s.replaceFirst(RegExp(r'\.?0+$'), '');
    return usesDecimalComma ? s.replaceAll('.', ',') : s;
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

  static String date(DateTime? d) {
    if (d == null) return '–';
    _ensure();
    return _date.format(d);
  }

  static String dateShort(DateTime d) {
    _ensure();
    return _dateShort.format(d);
  }

  static String dateTime(DateTime d) {
    _ensure();
    return _dateTime.format(d);
  }

  static String weekdayTime(DateTime d) {
    _ensure();
    return _weekdayTime.format(d);
  }

  static String time(DateTime d) {
    _ensure();
    return _time.format(d);
  }

  /// Tolerantes Parsen deutscher und englischer Zahleneingaben.
  static double? parse(String? text) {
    if (text == null) return null;
    var t = text.trim().replaceAll(RegExp(r'[^0-9,.\-]'), '');
    if (t.isEmpty) return null;
    if (t.contains(',') && t.contains('.')) {
      // Das zuletzt stehende Zeichen ist der Dezimaltrenner:
      // 1.234,5 → 1234.5 und 1,234.5 → 1234.5
      t = t.lastIndexOf(',') > t.lastIndexOf('.')
          ? t.replaceAll('.', '').replaceAll(',', '.')
          : t.replaceAll(',', '');
    } else {
      t = t.replaceAll(',', '.');
    }
    return double.tryParse(t);
  }
}
