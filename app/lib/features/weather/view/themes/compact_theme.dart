import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/weather.dart';
import '../weather_labels.dart';
import 'weather_icon.dart';
import 'weather_parts.dart';

/// All important numbers, and the next days.
class CompactTheme extends StatelessWidget {
  const CompactTheme(this.content, {super.key});

  static const _divider = Color(0x33FFFFFF);

  final WeatherContent content;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final weather = content.weather;
    final probability = weather.today?.precipitationProbability;

    return WeatherFrame(
      padding: const EdgeInsets.all(12),
      background: const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF343B42), Color(0xFF191D21)],
          ),
        ),
      ),
      child: Column(
        spacing: 10,
        children: [
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 12, 0),
                child: WeatherIcon(
                  weather.condition,
                  isDay: weather.isDay,
                  size: 62,
                  color: Colors.white,
                ),
              ),
              Container(width: 1, height: 84, color: _divider),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PlaceLabel(content.place),
                    TemperatureLabel(weather.temperature, fontSize: 42),
                    Text(
                      l10n.conditionLabel(weather.condition),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 10,
                    children: [
                      if (probability != null)
                        _Metric(Icons.water_drop_outlined, '$probability %'),
                      _Metric(
                        Icons.air,
                        l10n.windSpeed(weather.windSpeed.round()),
                      ),
                      _Metric(
                        Icons.thermostat,
                        l10n.feelsLike(weather.apparentTemperature.round()),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 1, color: _divider),
          Row(
            children: [
              for (final (i, day) in weather.days.indexed)
                Expanded(
                  child: _Day(
                    day,
                    label: i == 0
                        ? l10n.today
                        : DateFormat.E(l10n.localeName)
                              .format(day.date)
                              .replaceAll('.', ''),
                    isToday: i == 0,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      Icon(icon, size: 18),
      Text(text, style: const TextStyle(fontSize: 13)),
    ],
  );
}

class _Day extends StatelessWidget {
  const _Day(this.day, {required this.label, required this.isToday});

  final DailyWeather day;
  final String label;
  final bool isToday;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 8),
    decoration: BoxDecoration(
      color: isToday ? AppColors.primary : null,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      spacing: 4,
      children: [
        Text(
          label,
          maxLines: 1,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        // The accent color would be lost on the red background.
        isToday
            ? ColorFiltered(
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
                child: _icon,
              )
            : _icon,
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${day.maxTemperature.round()}°/${day.minTemperature.round()}°',
            maxLines: 1,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );

  Widget get _icon =>
      WeatherIcon(day.condition, isDay: true, size: 30, color: Colors.white);
}
