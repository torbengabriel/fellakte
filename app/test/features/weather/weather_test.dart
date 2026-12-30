import 'package:fellakte/features/weather/model/weather.dart';
import 'package:fellakte/features/weather/model/weather_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes.dart';

void main() {
  const cologne = FakeWeatherRepository.cologne;
  late TestApp app;

  setUp(() => app = TestApp());

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder tab(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  testWidgets('is off and loads nothing until it is turned on', (tester) async {
    await app.pump(tester);
    expect(find.textContaining('°'), findsNothing);
    expect(app.weather.requests, isEmpty);

    await tap(tester, tab('Einstellungen'));
    await tap(tester, find.byType(Switch));
    await tester.enterText(find.byType(TextField), ' Köln ');
    await tap(tester, find.byTooltip('Suchen'));
    await tap(tester, find.text('Nordrhein-Westfalen, Deutschland'));
    expect(app.weatherSettings.settings.activePlace?.name, 'Köln');

    await tap(tester, tab('Tiere'));
    expect(find.text('14° · Bewölkt'), findsOneWidget);
    expect(
      find.text('Bleibt in den nächsten 24 Stunden trocken'),
      findsOneWidget,
    );
  });

  testWidgets('stays off if no place is chosen', (tester) async {
    await app.pump(tester);
    await tap(tester, tab('Einstellungen'));
    await tap(tester, find.byType(Switch));

    await tester.enterText(find.byType(TextField), 'Nirgendwo');
    await tap(tester, find.byTooltip('Suchen'));
    expect(find.text('Keinen Ort mit diesem Namen gefunden.'), findsOneWidget);
    await tap(tester, find.byType(BackButton));

    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(app.weather.requests, isEmpty);
  });

  testWidgets('remembers the place while it is off', (tester) async {
    app.weatherSettings.settings = const WeatherSettings(
      isEnabled: true,
      place: cologne,
    );
    await app.pump(tester);
    expect(find.text('14° · Bewölkt'), findsOneWidget);

    await tap(tester, tab('Einstellungen'));
    await tap(tester, find.byType(Switch));
    await tap(tester, tab('Tiere'));
    expect(find.text('14° · Bewölkt'), findsNothing);

    await tap(tester, tab('Einstellungen'));
    await tap(tester, find.byType(Switch));
    await tap(tester, tab('Tiere'));
    expect(find.text('14° · Bewölkt'), findsOneWidget);
  });

  testWidgets('announces rain', (tester) async {
    app.weatherSettings.settings = const WeatherSettings(
      isEnabled: true,
      place: cologne,
    );
    app.weather.weather = Weather(
      temperature: 8.6,
      apparentTemperature: 7,
      windSpeed: 10,
      windDirection: 0,
      condition: WeatherCondition.partlyCloudy,
      isDay: true,
      precipitation: [
        PrecipitationPeriod(
          kind: PrecipitationKind.rain,
          startsAt: DateTime(2026, 6, 15, 15),
          endsAt: DateTime(2026, 6, 15, 17),
          probability: 70,
        ),
      ],
    );
    await app.pump(tester);

    expect(find.text('9° · Leicht bewölkt'), findsOneWidget);
    expect(find.text('Regen 15:00–17:00 Uhr (70\u00a0%)'), findsOneWidget);
  });

  testWidgets('a failure does not get in the way of the pets', (tester) async {
    app.weatherSettings.settings = const WeatherSettings(
      isEnabled: true,
      place: cologne,
    );
    app.weather.isOffline = true;
    await app.pump(tester);
    expect(find.text('Noch keine Tiere'), findsOneWidget);

    app.weather.isOffline = false;
    await tap(tester, find.text('Wetter gerade nicht verfügbar'));
    expect(find.text('14° · Bewölkt'), findsOneWidget);
  });
}
