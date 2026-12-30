import '../../../core/calendar.dart';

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
    required this.apparentTemperature,
    required this.condition,
    required this.isDay,
    required this.windSpeed,
    required this.windDirection,
    this.precipitation = const [],
    this.hours = const [],
    this.days = const [],
  });

  factory Weather.fromJson(Map<String, Object?> json) => Weather(
    temperature: (json['temperature']! as num).toDouble(),
    apparentTemperature: (json['apparentTemperature']! as num).toDouble(),
    condition: WeatherCondition.fromApi(json['condition']! as String),
    isDay: json['isDay']! as bool,
    windSpeed: (json['windSpeed']! as num).toDouble(),
    windDirection: (json['windDirection']! as num).toDouble(),
    precipitation: [
      for (final item in json['precipitation']! as List<Object?>)
        PrecipitationPeriod.fromJson(item! as Map<String, Object?>),
    ],
    hours: [
      for (final item in json['hours']! as List<Object?>)
        HourlyWeather.fromJson(item! as Map<String, Object?>),
    ],
    days: [
      for (final item in json['days']! as List<Object?>)
        DailyWeather.fromJson(item! as Map<String, Object?>),
    ],
  );

  /// In degrees Celsius.
  final double temperature;

  /// What it feels like, in degrees Celsius.
  final double apparentTemperature;

  final WeatherCondition condition;
  final bool isDay;

  /// In kilometers per hour.
  final double windSpeed;

  /// Where the wind comes from, in degrees: 0 is north, 90 is east.
  final double windDirection;

  /// Rain and snow within the next 24 hours, in order.
  final List<PrecipitationPeriod> precipitation;

  /// The next full hours, in order.
  final List<HourlyWeather> hours;

  /// Today and the days after.
  final List<DailyWeather> days;

  DailyWeather? get today => days.firstOrNull;
}

class HourlyWeather {
  const HourlyWeather({
    required this.time,
    required this.temperature,
    required this.condition,
    required this.isDay,
  });

  factory HourlyWeather.fromJson(Map<String, Object?> json) => HourlyWeather(
    time: DateTime.parse(json['time']! as String).toLocal(),
    temperature: (json['temperature']! as num).toDouble(),
    condition: WeatherCondition.fromApi(json['condition']! as String),
    isDay: json['isDay']! as bool,
  );

  final DateTime time;
  final double temperature;
  final WeatherCondition condition;
  final bool isDay;
}

class DailyWeather {
  const DailyWeather({
    required this.date,
    required this.condition,
    required this.maxTemperature,
    required this.minTemperature,
    required this.precipitation,
    this.precipitationProbability,
    this.sunrise,
    this.sunset,
  });

  factory DailyWeather.fromJson(Map<String, Object?> json) => DailyWeather(
    date: parseDate(json['date'])!,
    condition: WeatherCondition.fromApi(json['condition']! as String),
    maxTemperature: (json['maxTemperature']! as num).toDouble(),
    minTemperature: (json['minTemperature']! as num).toDouble(),
    precipitation: (json['precipitation']! as num).toDouble(),
    precipitationProbability: json['precipitationProbability'] as int?,
    sunrise: parseDate(json['sunrise'])?.toLocal(),
    sunset: parseDate(json['sunset'])?.toLocal(),
  );

  final DateTime date;

  /// The most severe weather of the day.
  final WeatherCondition condition;

  final double maxTemperature;
  final double minTemperature;

  /// In millimeters.
  final double precipitation;

  /// In percent, if known.
  final int? precipitationProbability;

  final DateTime? sunrise;
  final DateTime? sunset;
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
