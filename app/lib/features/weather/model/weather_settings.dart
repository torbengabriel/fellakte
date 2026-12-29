import 'place.dart';

/// Whether and where the weather is shown. Off until the user turns it on.
class WeatherSettings {
  const WeatherSettings({this.isEnabled = false, this.place});

  factory WeatherSettings.fromJson(Map<String, Object?> json) =>
      WeatherSettings(
        isEnabled: json['isEnabled']! as bool,
        place: switch (json['place']) {
          final Map<String, Object?> place => Place.fromJson(place),
          _ => null,
        },
      );

  final bool isEnabled;

  /// Remembered while the weather is turned off.
  final Place? place;

  /// The place to load the weather for, or null if it must not be loaded.
  Place? get activePlace => isEnabled ? place : null;

  Map<String, Object?> toJson() => {
    'isEnabled': isEnabled,
    'place': place?.toJson(),
  };
}
