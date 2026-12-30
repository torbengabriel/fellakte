import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../model/weather.dart';

/// Shared by the themes that paint a sky.
extension Sky on Weather {
  /// From top to bottom. Always dark enough for white text.
  List<Color> get skyColors => switch (condition) {
    WeatherCondition.clear when isDay => const [
      Color(0xFF1C66AD),
      Color(0xFF4A93D3),
    ],
    WeatherCondition.clear => const [Color(0xFF0E1530), Color(0xFF2B3A66)],
    WeatherCondition.partlyCloudy when isDay => const [
      Color(0xFF2F6DA6),
      Color(0xFF6A98BF),
    ],
    WeatherCondition.snow => const [Color(0xFF4F6B86), Color(0xFF8197AC)],
    WeatherCondition.fog => const [Color(0xFF5F6A73), Color(0xFF818B93)],
    WeatherCondition.thunderstorm => const [
      Color(0xFF232B39),
      Color(0xFF4A5567),
    ],
    _ when isDay => const [Color(0xFF45627C), Color(0xFF7690A8)],
    _ => const [Color(0xFF1D2838), Color(0xFF43536A)],
  };

  bool get hasClouds => condition != WeatherCondition.clear;

  bool get hasRain => switch (condition) {
    WeatherCondition.drizzle ||
    WeatherCondition.rain ||
    WeatherCondition.freezingRain ||
    WeatherCondition.thunderstorm => true,
    _ => false,
  };

  bool get hasSnow =>
      condition == WeatherCondition.snow ||
      condition == WeatherCondition.freezingRain;

  /// Whether the sun, or the moon and the stars, can be seen.
  bool get isSkyVisible =>
      condition == WeatherCondition.clear ||
      condition == WeatherCondition.partlyCloudy;
}

/// Something small at a random but always equal place.
class Particle {
  const Particle(this.x, this.y, this.size, this.phase);

  /// From 0 to 1, like [y].
  final double x;
  final double y;

  /// From 0 to 1.
  final double size;

  /// From 0 to 1, so that not all move alike.
  final double phase;

  static List<Particle> scatter(int count, {required int seed}) {
    final random = Random(seed);
    return [
      for (var i = 0; i < count; i++)
        Particle(
          random.nextDouble(),
          random.nextDouble(),
          random.nextDouble(),
          random.nextDouble(),
        ),
    ];
  }
}
