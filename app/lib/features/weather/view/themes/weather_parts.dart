import 'package:material_ui/material_ui.dart';

import '../../../../core/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/place.dart';
import '../../model/weather.dart';
import '../weather_labels.dart';

/// What a theme shows.
typedef WeatherContent = ({Weather weather, Place place, DateTime now});

/// The rounded area of a theme with its [background].
class WeatherFrame extends StatelessWidget {
  const WeatherFrame({
    super.key,
    required this.background,
    required this.child,
    this.foreground = Colors.white,
    this.padding = const EdgeInsets.all(20),
    this.minHeight = 200,
  });

  /// Fills the whole area behind [child].
  final Widget background;

  final Color foreground;
  final EdgeInsets padding;
  final double minHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: Stack(
      children: [
        Positioned.fill(child: RepaintBoundary(child: background)),
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: minHeight,
            minWidth: double.infinity,
          ),
          child: Padding(
            padding: padding,
            child: DefaultTextStyle.merge(
              style: TextStyle(color: foreground),
              child: IconTheme.merge(
                data: IconThemeData(color: foreground),
                child: child,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class PlaceLabel extends StatelessWidget {
  const PlaceLabel(this.place, {super.key, this.pinColor});

  final Place place;

  /// Like the text if it is null.
  final Color? pinColor;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: [
      Icon(Icons.location_on, size: 18, color: pinColor),
      Flexible(
        child: Text(
          place.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
}

class TemperatureLabel extends StatelessWidget {
  const TemperatureLabel(this.temperature, {super.key, this.fontSize = 52});

  final double temperature;
  final double fontSize;

  @override
  Widget build(BuildContext context) => Text(
    '${temperature.round()}°',
    style: TextStyle(
      fontSize: fontSize,
      height: 1.1,
      fontWeight: FontWeight.w700,
      letterSpacing: -1.5,
    ),
  );
}

/// The highest and the lowest temperature of today.
class TemperatureRange extends StatelessWidget {
  const TemperatureRange(this.day, {super.key});

  final DailyWeather day;

  @override
  Widget build(BuildContext context) => Text(
    '↑ ${day.maxTemperature.round()}°  ↓ ${day.minTemperature.round()}°',
    semanticsLabel: AppLocalizations.of(
      context,
    ).temperatureRange(day.maxTemperature.round(), day.minTemperature.round()),
    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
  );
}

/// Place, temperature, weather and the range of today, one below the other.
class WeatherSummary extends StatelessWidget {
  const WeatherSummary(this.content, {super.key, this.pinColor});

  final WeatherContent content;
  final Color? pinColor;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      PlaceLabel(content.place, pinColor: pinColor),
      TemperatureLabel(content.weather.temperature),
      Text(
        AppLocalizations.of(context).conditionLabel(content.weather.condition),
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
      if (content.weather.today case final today?) ...[
        const SizedBox(height: 6),
        TemperatureRange(today),
      ],
    ],
  );
}

/// When it rains or snows. This is what matters for a walk, so every theme
/// has it.
class PrecipitationLines extends StatelessWidget {
  const PrecipitationLines(this.content, {super.key});

  /// More would be hard to take in at a glance.
  static const _maxPeriods = 2;

  final WeatherContent content;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final periods = content.weather.precipitation;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        if (periods.isEmpty)
          Text(
            l10n.staysDry,
            style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
          ),
        for (final period in periods.take(_maxPeriods))
          Text(
            l10n.precipitationLabel(period, content.now),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
      ],
    );
  }
}
