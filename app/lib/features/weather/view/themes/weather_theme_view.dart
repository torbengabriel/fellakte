import 'package:flutter/widgets.dart';

import '../../model/weather_theme.dart';
import 'animation_theme.dart';
import 'compact_theme.dart';
import 'minimal_theme.dart';
import 'panorama_theme.dart';
import 'standard_theme.dart';
import 'timeline_theme.dart';
import 'weather_parts.dart';

/// Shows the weather in the look of [theme].
class WeatherThemeView extends StatelessWidget {
  const WeatherThemeView(this.theme, this.content, {super.key});

  final WeatherTheme theme;
  final WeatherContent content;

  @override
  Widget build(BuildContext context) => switch (theme) {
    // Has the times of rain inside the card.
    WeatherTheme.standard => StandardTheme(content),
    WeatherTheme.panorama => _withPrecipitation(PanoramaTheme(content)),
    WeatherTheme.timeline => _withPrecipitation(TimelineTheme(content)),
    WeatherTheme.compact => _withPrecipitation(CompactTheme(content)),
    WeatherTheme.minimal => _withPrecipitation(MinimalTheme(content)),
    WeatherTheme.animated => _withPrecipitation(AnimationTheme(content)),
  };

  Widget _withPrecipitation(Widget card) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      card,
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
        child: PrecipitationLines(content),
      ),
    ],
  );
}
