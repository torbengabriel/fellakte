import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/calendar.dart';
import '../../../core/page_width.dart';
import '../../../l10n/app_localizations.dart';
import '../data/weather_repository.dart';
import '../data/weather_settings_controller.dart';
import '../model/place.dart';
import '../model/weather.dart';
import '../model/weather_theme.dart';
import 'themes/weather_theme_view.dart';
import 'weather_labels.dart';

/// Shows every theme as it will look, and lets the user choose one.
class WeatherThemePage extends ConsumerWidget {
  const WeatherThemePage({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const WeatherThemePage()));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(weatherSettingsProvider).value;
    final now = ref.watch(nowProvider)();
    final content = (
      weather: ref.watch(weatherProvider).value ?? _exampleWeather(now),
      place:
          settings?.place ??
          Place(name: l10n.examplePlace, latitude: 0, longitude: 0),
      now: now,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.chooseTheme,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: PageWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              for (final theme in WeatherTheme.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 28),
                  child: _ThemeOption(
                    theme,
                    isSelected: theme == settings?.theme,
                    onTap: () => ref
                        .read(weatherSettingsProvider.notifier)
                        .changeTheme(theme),
                    preview: WeatherThemeView(theme, content),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// For the preview if the real weather is not available.
  static Weather _exampleWeather(DateTime now) {
    final hour = DateTime(now.year, now.month, now.day, now.hour);
    return Weather(
      temperature: 9,
      apparentTemperature: 6,
      condition: WeatherCondition.rain,
      isDay: true,
      windSpeed: 21,
      windDirection: 225,
      hours: [
        for (var i = 1; i <= 12; i++)
          HourlyWeather(
            time: hour.add(Duration(hours: i)),
            temperature: i <= 3 ? 9 + i * 0.7 : 12 - i * 0.4,
            condition: i <= 4 ? WeatherCondition.rain : WeatherCondition.cloudy,
            isDay: true,
          ),
      ],
      days: [
        for (var i = 0; i < 5; i++)
          DailyWeather(
            date: addDays(now, i),
            condition: const [
              WeatherCondition.rain,
              WeatherCondition.partlyCloudy,
              WeatherCondition.partlyCloudy,
              WeatherCondition.cloudy,
              WeatherCondition.clear,
            ][i],
            maxTemperature: 11.0 + i,
            minTemperature: 6,
            precipitation: 6.2,
            precipitationProbability: 100,
            sunrise: DateTime(now.year, now.month, now.day, 8, 30),
            sunset: DateTime(now.year, now.month, now.day, 16, 30),
          ),
      ],
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption(
    this.theme, {
    required this.isSelected,
    required this.onTap,
    required this.preview,
  });

  final WeatherTheme theme;
  final bool isSelected;
  final VoidCallback onTap;
  final Widget preview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              spacing: 12,
              children: [
                Icon(
                  isSelected
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: isSelected ? AppColors.primary : AppColors.textMuted,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.themeName(theme),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l10n.themeDescription(theme),
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // The name says enough for screen readers.
            ExcludeSemantics(child: preview),
          ],
        ),
      ),
    );
  }
}
