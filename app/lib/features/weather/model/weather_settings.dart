import 'place.dart';
import 'weather_theme.dart';

/// Whether and where the weather is shown. Off until the user turns it on.
class WeatherSettings {
  const WeatherSettings({
    this.isEnabled = false,
    this.place,
    this.theme = WeatherTheme.standard,
  });

  factory WeatherSettings.fromJson(Map<String, Object?> json) =>
      WeatherSettings(
        isEnabled: json['isEnabled']! as bool,
        place: switch (json['place']) {
          final Map<String, Object?> place => Place.fromJson(place),
          _ => null,
        },
        theme: WeatherTheme.fromName(json['theme']),
      );

  final bool isEnabled;

  /// Remembered while the weather is turned off.
  final Place? place;

  final WeatherTheme theme;

  /// The place to load the weather for, or null if it must not be loaded.
  Place? get activePlace => isEnabled ? place : null;

  WeatherSettings copyWith({
    bool? isEnabled,
    Place? place,
    WeatherTheme? theme,
  }) => WeatherSettings(
    isEnabled: isEnabled ?? this.isEnabled,
    place: place ?? this.place,
    theme: theme ?? this.theme,
  );

  Map<String, Object?> toJson() => {
    'isEnabled': isEnabled,
    'place': place?.toJson(),
    'theme': theme.name,
  };
}
