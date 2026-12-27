import 'json_utils.dart';

class Roaster {
  const Roaster({
    this.id = '',
    this.collectionId = '',
    required this.name,
    this.country = '',
    this.city = '',
    this.latitude,
    this.longitude,
    this.focus = '',
    this.philosophy = '',
    this.website = '',
    this.image = '',
  });

  final String id;
  final String collectionId;
  final String name;
  final String country;
  final String city;
  final double? latitude;
  final double? longitude;
  final String focus;
  final String philosophy;
  final String website;
  final String image;

  bool get hasLocation => latitude != null && longitude != null;
  String get locationLabel => [city, country].where((e) => e.isNotEmpty).join(', ');

  factory Roaster.fromJson(Map<String, dynamic> j) {
    final lat = asDouble(j['latitude']);
    final lng = asDouble(j['longitude']);
    // PocketBase speichert leere Zahlen als 0 – (0,0) gilt als „kein Standort“.
    final noLoc = (lat ?? 0) == 0 && (lng ?? 0) == 0;
    return Roaster(
      id: asString(j['id']),
      collectionId: asString(j['collectionId']),
      name: asString(j['name']),
      country: asString(j['country']),
      city: asString(j['city']),
      latitude: noLoc ? null : lat,
      longitude: noLoc ? null : lng,
      focus: asString(j['focus']),
      philosophy: asString(j['philosophy']),
      website: asString(j['website']),
      image: asString(j['image']),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'country': country,
        'city': city,
        'latitude': latitude,
        'longitude': longitude,
        'focus': focus,
        'philosophy': philosophy,
        'website': website,
      };
}
