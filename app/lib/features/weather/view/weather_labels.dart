import 'package:intl/intl.dart';

import '../../../core/calendar.dart';
import '../../../l10n/app_localizations.dart';
import '../model/weather.dart';

extension WeatherLabels on AppLocalizations {
  String conditionLabel(WeatherCondition condition) => switch (condition) {
    WeatherCondition.unknown => weather,
    WeatherCondition.clear => weatherClear,
    WeatherCondition.partlyCloudy => weatherPartlyCloudy,
    WeatherCondition.cloudy => weatherCloudy,
    WeatherCondition.fog => weatherFog,
    WeatherCondition.drizzle => weatherDrizzle,
    WeatherCondition.rain => weatherRain,
    WeatherCondition.freezingRain => weatherFreezingRain,
    WeatherCondition.snow => weatherSnow,
    WeatherCondition.thunderstorm => weatherThunderstorm,
  };

  /// For example "Regen 15:00–17:00 Uhr (70 %)".
  String precipitationLabel(PrecipitationPeriod period, DateTime now) {
    final PrecipitationPeriod(:startsAt, :endsAt, :probability) = period;
    final format = DateFormat.Hm(localeName);
    final kind = switch (period.kind) {
      PrecipitationKind.rain => weatherRain,
      PrecipitationKind.snow => weatherSnow,
    };
    final start = format.format(startsAt);
    final end = format.format(endsAt);

    final text = !startsAt.isAfter(now)
        ? precipitationUntil(kind, end)
        : daysBetween(now, startsAt) > 0
        ? precipitationTomorrow(kind, start, end)
        : precipitationToday(kind, start, end);
    return probability == null
        ? text
        : precipitationProbability(text, probability);
  }
}
