import 'package:fellakte/features/weather/model/weather.dart';
import 'package:fellakte/features/weather/view/weather_labels.dart';
import 'package:fellakte/l10n/app_localizations_de.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  final l10n = AppLocalizationsDe();
  final now = DateTime(2026, 6, 15, 12, 20);

  setUpAll(() => initializeDateFormatting('de'));

  String label(
    DateTime startsAt,
    DateTime endsAt, {
    PrecipitationKind kind = PrecipitationKind.rain,
    int? probability,
  }) => l10n.precipitationLabel(
    PrecipitationPeriod(
      kind: kind,
      startsAt: startsAt,
      endsAt: endsAt,
      probability: probability,
    ),
    now,
  );

  test('says when it starts and ends', () {
    expect(
      label(
        DateTime(2026, 6, 15, 15),
        DateTime(2026, 6, 15, 17),
        probability: 70,
      ),
      'Regen 15:00–17:00 Uhr (70\u00a0%)',
    );
  });

  test('says only when it ends if it has started', () {
    expect(
      label(DateTime(2026, 6, 15, 12), DateTime(2026, 6, 15, 14)),
      'Regen bis 14:00 Uhr',
    );
  });

  test('mentions tomorrow', () {
    expect(
      label(
        DateTime(2026, 6, 16),
        DateTime(2026, 6, 16, 6),
        kind: PrecipitationKind.snow,
      ),
      'Schnee morgen 00:00–06:00 Uhr',
    );
  });

  test('names the wind by where it comes from', () {
    expect(l10n.windDirectionLabel(0), 'N');
    expect(l10n.windDirectionLabel(100), 'O');
    expect(l10n.windDirectionLabel(225), 'SW');
    expect(l10n.windDirectionLabel(350), 'N');
  });
}
