import 'package:material_ui/material_ui.dart';

import '../../../../core/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/weather.dart';
import '../weather_labels.dart';
import 'weather_parts.dart';

/// Looks like the other cards of the app.
class StandardTheme extends StatelessWidget {
  const StandardTheme(this.content, {super.key});

  final WeatherContent content;

  @override
  Widget build(BuildContext context) {
    final weather = content.weather;
    final condition = AppLocalizations.of(context)
        .conditionLabel(weather.condition);

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(_icon, size: 40, color: AppColors.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  '${weather.temperature.round()}° · $condition',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                PrecipitationLines(content),
                Text(
                  content.place.name,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData get _icon => switch (content.weather.condition) {
    WeatherCondition.clear =>
      content.weather.isDay
          ? Icons.wb_sunny_outlined
          : Icons.nightlight_outlined,
    WeatherCondition.partlyCloudy ||
    WeatherCondition.cloudy ||
    WeatherCondition.unknown => Icons.cloud_outlined,
    WeatherCondition.fog => Icons.foggy,
    WeatherCondition.drizzle ||
    WeatherCondition.rain => Icons.water_drop_outlined,
    WeatherCondition.freezingRain || WeatherCondition.snow => Icons.ac_unit,
    WeatherCondition.thunderstorm => Icons.thunderstorm_outlined,
  };
}
