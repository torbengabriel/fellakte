import 'package:fellakte/features/weather/data/weather_settings_store.dart';
import 'package:fellakte/features/weather/model/weather_settings.dart';
import 'package:fellakte/features/weather/model/weather_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../fakes.dart';

void main() {
  test('settings survive a restart', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    WeatherSettingsStore store() =>
        DeviceWeatherSettingsStore(SharedPreferencesAsync());
    expect((await store().load()).isEnabled, isFalse);

    await store().save(
      const WeatherSettings(
        isEnabled: true,
        place: FakeWeatherRepository.cologne,
        theme: WeatherTheme.compact,
      ),
    );

    final settings = await store().load();
    expect(settings.theme, WeatherTheme.compact);
    expect(settings.activePlace?.toJson(), {
      'name': 'Köln',
      'latitude': 50.93,
      'longitude': 6.95,
      'region': 'Nordrhein-Westfalen',
      'country': 'Deutschland',
    });
  });

  test('settings from before there were themes still work', () {
    final settings = WeatherSettings.fromJson({
      'isEnabled': true,
      'place': FakeWeatherRepository.cologne.toJson(),
    });

    expect(settings.activePlace?.name, 'Köln');
    expect(settings.theme, WeatherTheme.standard);
  });
}
