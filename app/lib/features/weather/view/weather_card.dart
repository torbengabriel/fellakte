import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/calendar.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/app_localizations.dart';
import '../data/weather_repository.dart';
import '../data/weather_settings_controller.dart';
import '../model/place.dart';
import '../model/weather.dart';
import 'weather_labels.dart';

/// The weather for the next walk. Takes no space if it is turned off.
class WeatherCard extends ConsumerWidget {
  const WeatherCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final place = ref.watch(weatherSettingsProvider).value?.activePlace;
    if (place == null) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    final weather = ref.watch(weatherProvider);

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: switch (weather) {
        AsyncValue(:final value?, hasError: false) => AppCard(
          padding: const EdgeInsets.all(16),
          child: _Report(value, place: place, now: ref.watch(nowProvider)()),
        ),
        AsyncValue(hasError: true, isLoading: false) => AppCard(
          onTap: () => ref.invalidate(weatherProvider),
          padding: const EdgeInsets.all(16),
          child: _Message(Icons.refresh, l10n.weatherUnavailable),
        ),
        _ => AppCard(
          padding: const EdgeInsets.all(16),
          child: _Message(Icons.cloud_outlined, l10n.weatherLoading),
        ),
      },
    );
  }
}

const _mutedStyle = TextStyle(fontSize: 15, color: AppColors.textMuted);

class _Report extends StatelessWidget {
  const _Report(this.weather, {required this.place, required this.now});

  /// More would be hard to take in at a glance.
  static const _maxPeriods = 2;

  final Weather weather;
  final Place place;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      children: [
        Icon(_icon, size: 40, color: AppColors.primary),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(
                '${weather.temperature.round()}° · '
                '${l10n.conditionLabel(weather.condition)}',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (weather.precipitation.isEmpty)
                Text(l10n.staysDry, style: _mutedStyle),
              for (final period in weather.precipitation.take(_maxPeriods))
                Text(
                  l10n.precipitationLabel(period, now),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              Text(place.name, style: _mutedStyle),
            ],
          ),
        ),
      ],
    );
  }

  IconData get _icon => switch (weather.condition) {
    WeatherCondition.clear =>
      weather.isDay ? Icons.wb_sunny_outlined : Icons.nightlight_outlined,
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

class _Message extends StatelessWidget {
  const _Message(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 24, color: AppColors.textMuted),
      const SizedBox(width: 16),
      Expanded(child: Text(text, style: _mutedStyle)),
    ],
  );
}
