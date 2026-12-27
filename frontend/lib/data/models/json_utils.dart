/// Hilfsfunktionen für die tolerante Umwandlung von PocketBase-JSON.
library;

double? asDouble(Object? v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  if (v is String) {
    if (v.trim().isEmpty) return null;
    return double.tryParse(v.replaceAll(',', '.'));
  }
  return null;
}

int? asInt(Object? v) => asDouble(v)?.round();

String asString(Object? v) => v == null ? '' : v.toString();

String? asNullableString(Object? v) {
  final s = asString(v);
  return s.isEmpty ? null : s;
}

bool asBool(Object? v) => v == true || v == 'true' || v == 1;

/// PocketBase liefert Datumswerte als `2024-05-01 08:00:00.000Z`.
DateTime? asDate(Object? v) {
  if (v == null) return null;
  final s = v.toString().trim();
  if (s.isEmpty) return null;
  return DateTime.tryParse(s.replaceFirst(' ', 'T'))?.toLocal();
}

String? dateToApi(DateTime? d) => d?.toUtc().toIso8601String();

List<String> asStringList(Object? v) {
  if (v is List) {
    return v.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
  }
  if (v is String && v.trim().isNotEmpty) {
    return v.split(RegExp(r'[,;]')).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }
  return const [];
}
