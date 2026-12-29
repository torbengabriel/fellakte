/// A place to show the weather for.
class Place {
  const Place({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.region,
    this.country,
  });

  factory Place.fromJson(Map<String, Object?> json) => Place(
    name: json['name']! as String,
    latitude: (json['latitude']! as num).toDouble(),
    longitude: (json['longitude']! as num).toDouble(),
    region: json['region'] as String?,
    country: json['country'] as String?,
  );

  final String name;
  final double latitude;
  final double longitude;
  final String? region;
  final String? country;

  /// Tells places with the same name apart, e.g. "Hessen, Deutschland".
  String get area => [?region, ?country].join(', ');

  Map<String, Object?> toJson() => {
    'name': name,
    'latitude': latitude,
    'longitude': longitude,
    'region': region,
    'country': country,
  };
}
