import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/page_width.dart';
import '../../../core/widgets/headings.dart';
import '../../../l10n/app_localizations.dart';
import '../../weather/data/weather_settings_controller.dart';
import '../../weather/model/weather_settings.dart';
import '../../weather/view/place_search_page.dart';
import '../../weather/view/weather_labels.dart';
import '../../weather/view/weather_theme_page.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final weather =
        ref.watch(weatherSettingsProvider).value ?? const WeatherSettings();
    const noteStyle = TextStyle(fontSize: 13, color: AppColors.textMuted);

    return Scaffold(
      body: SafeArea(
        child: PageWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            children: [
              PageHeading(l10n.settings),
              const SizedBox(height: 24),
              SectionHeading(l10n.weather),
              const SizedBox(height: 12),
              _Group([
                SwitchListTile(
                  title: Text(l10n.showWeather),
                  subtitle: Text(l10n.showWeatherHint),
                  value: weather.isEnabled,
                  onChanged: (isOn) => _setWeather(context, ref, isOn, weather),
                ),
                if (weather.activePlace case final place?)
                  ListTile(
                    title: Text(l10n.place),
                    subtitle: Text(place.name),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _choosePlace(context, ref),
                  ),
                if (weather.isEnabled)
                  ListTile(
                    title: Text(l10n.weatherTheme),
                    subtitle: Text(l10n.themeName(weather.theme)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => WeatherThemePage.open(context),
                  ),
              ]),
              const SizedBox(height: 12),
              Text(l10n.weatherPrivacy, style: noteStyle),
              const SizedBox(height: 8),
              Text(l10n.weatherSource, style: noteStyle),
              const SizedBox(height: 28),
              SectionHeading(l10n.about),
              const SizedBox(height: 12),
              _Group([
                ListTile(
                  title: Text(l10n.licenses),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: l10n.appTitle,
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _setWeather(
    BuildContext context,
    WidgetRef ref,
    bool isOn,
    WeatherSettings current,
  ) async {
    final settings = ref.read(weatherSettingsProvider.notifier);
    if (!isOn) {
      await settings.turnOff();
    } else if (current.place case final place?) {
      await settings.turnOn(place);
    } else {
      await _choosePlace(context, ref);
    }
  }

  /// Without a choice, everything stays as it was.
  Future<void> _choosePlace(BuildContext context, WidgetRef ref) async {
    final settings = ref.read(weatherSettingsProvider.notifier);
    final place = await PlaceSearchPage.open(context);
    if (place != null) {
      await settings.turnOn(place);
    }
  }
}

class _Group extends StatelessWidget {
  const _Group(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(20),
    clipBehavior: Clip.antiAlias,
    child: Column(children: children),
  );
}
