import 'package:fellakte/features/weather/model/weather.dart';
import 'package:fellakte/features/weather/model/weather_settings.dart';
import 'package:fellakte/features/weather/model/weather_theme.dart';
import 'package:fellakte/features/weather/view/themes/animation_theme.dart';
import 'package:fellakte/features/weather/view/themes/compact_theme.dart';
import 'package:fellakte/features/weather/view/themes/panorama_theme.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes.dart';

Weather _weather(WeatherCondition condition, {bool isDay = true}) => Weather(
  temperature: -11.4,
  apparentTemperature: -18,
  condition: condition,
  isDay: isDay,
  windSpeed: 104,
  windDirection: 225,
  precipitation: [
    PrecipitationPeriod(
      kind: PrecipitationKind.rain,
      startsAt: DateTime(2026, 6, 15, 15),
      endsAt: DateTime(2026, 6, 15, 17),
      probability: 70,
    ),
  ],
  hours: [
    for (var i = 1; i <= 24; i++)
      HourlyWeather(
        time: DateTime(2026, 6, 15, 12 + i),
        temperature: -11.0 + i,
        condition: condition,
        isDay: isDay,
      ),
  ],
  days: [
    for (var i = 0; i < 5; i++)
      DailyWeather(
        date: DateTime(2026, 6, 15 + i),
        condition: condition,
        maxTemperature: -10,
        minTemperature: -23,
        precipitation: 6.2,
        precipitationProbability: 100,
        sunrise: DateTime(2026, 6, 15 + i, 5, 17),
        sunset: DateTime(2026, 6, 15 + i, 21, 47),
      ),
  ],
);

void main() {
  late TestApp app;

  setUp(() => app = TestApp());

  void use(WeatherTheme theme) =>
      app.weatherSettings.settings = WeatherSettings(
        isEnabled: true,
        place: FakeWeatherRepository.cologne,
        theme: theme,
      );

  void turnAnimationsOff(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  for (final theme in WeatherTheme.values) {
    testWidgets('${theme.name} fits every weather', (tester) async {
      turnAnimationsOff(tester);
      use(theme);

      for (final condition in WeatherCondition.values) {
        for (final isDay in [true, false]) {
          app.weather.weather = _weather(condition, isDay: isDay);
          await tester.pumpWidget(const SizedBox());
          await app.pump(tester);

          expect(find.textContaining('-11°'), findsWidgets);
          expect(
            find.text('Regen 15:00–17:00 Uhr (70\u00a0%)'),
            findsOneWidget,
          );
        }
      }
    });

    testWidgets('${theme.name} copes without a forecast', (tester) async {
      turnAnimationsOff(tester);
      use(theme);
      await app.pump(tester);

      expect(find.textContaining('14°'), findsOneWidget);
    });
  }

  testWidgets('the user chooses a theme by its preview', (tester) async {
    turnAnimationsOff(tester);
    use(WeatherTheme.standard);
    app.weather.weather = _weather(WeatherCondition.rain);
    await app.pump(tester);
    await tester.tap(find.text('Einstellungen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Design'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PanoramaTheme));
    await tester.pumpAndSettle();
    expect(app.weatherSettings.settings.theme, WeatherTheme.panorama);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Panorama'), findsOneWidget);

    await tester.tap(find.text('Tiere'));
    await tester.pumpAndSettle();
    expect(find.byType(PanoramaTheme), findsOneWidget);
    expect(find.text('6,2 mm'), findsOneWidget);
    expect(find.text('SW'), findsOneWidget);
    expect(find.text('05:17'), findsOneWidget);
  });

  testWidgets('keeps the theme while the weather is off', (tester) async {
    use(WeatherTheme.compact);
    await app.pump(tester);
    await tester.tap(find.text('Einstellungen'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Design'), findsNothing);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiere'));
    await tester.pumpAndSettle();
    expect(find.byType(CompactTheme), findsOneWidget);
  });

  testWidgets('moves only while it can be seen', (tester) async {
    turnAnimationsOff(tester);
    use(WeatherTheme.animated);
    app.weather.weather = _weather(WeatherCondition.snow);
    await app.pump(tester);
    expect(find.byType(AnimationTheme), findsOneWidget);
    expect(SchedulerBinding.instance.transientCallbackCount, 0);

    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(SchedulerBinding.instance.transientCallbackCount, greaterThan(0));

    await tester.tap(find.text('Einstellungen'));
    // Would time out if the animation went on.
    await tester.pumpAndSettle();
  });
}
