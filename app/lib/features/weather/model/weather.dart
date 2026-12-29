/// The names match the values of the API.
enum WeatherCondition {
  unknown,
  clear,
  partlyCloudy,
  cloudy,
  fog,
  drizzle,
  rain,
  freezingRain,
  snow,
  thunderstorm;

  static WeatherCondition fromApi(String value) =>
      values.asNameMap()[value] ?? unknown;
}

/// The names match the values of the API.
enum PrecipitationKind { rain, snow }

/// The weather now, and when to stay inside.
class Weather {
  const Weather({
    required this.temperature,
    required this.condition,
    required this.isDay,
    this.precipitation = const [],
  });

  factory Weather.fromJson(Map<String, Object?> json) => Weather(
    temperature: (json['temperature']! as num).toDouble(),
    condition: WeatherCondition.fromApi(json['condition']! as String),
    isDay: json['isDay']! as bool,
    precipitation: [
      for (final item in json['precipitation']! as List<Object?>)
        PrecipitationPeriod.fromJson(item! as Map<String, Object?>),
    ],
  );

  /// In degrees Celsius.
  final double temperature;

  final WeatherCondition condition;
  final bool isDay;

  /// Rain and snow within the next 24 hours, in order.
  final List<PrecipitationPeriod> precipitation;
}

class PrecipitationPeriod {
  const PrecipitationPeriod({
    required this.kind,
    required this.startsAt,
    required this.endsAt,
    this.probability,
  });

  factory PrecipitationPeriod.fromJson(Map<String, Object?> json) =>
      PrecipitationPeriod(
        kind: PrecipitationKind.values.byName(json['kind']! as String),
        startsAt: DateTime.parse(json['startsAt']! as String).toLocal(),
        endsAt: DateTime.parse(json['endsAt']! as String).toLocal(),
        probability: json['probability'] as int?,
      );

  final PrecipitationKind kind;
  final DateTime startsAt;
  final DateTime endsAt;

  /// In percent, if known.
  final int? probability;
}
