import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/calendar.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/app_localizations.dart';
import '../data/weather_repository.dart';
import '../data/weather_settings_controller.dart';
import 'themes/weather_theme_view.dart';

/// The weather for the next walk. Takes no space if it is turned off.
class WeatherCard extends ConsumerWidget {
  const WeatherCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(weatherSettingsProvider).value;
    final place = settings?.activePlace;
    if (settings == null || place == null) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    final weather = ref.watch(weatherProvider);

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: switch (weather) {
        AsyncValue(:final value?, hasError: false) => WeatherThemeView(
          settings.theme,
          (weather: value, place: place, now: ref.watch(nowProvider)()),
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

class _Message extends StatelessWidget {
  const _Message(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 24, color: AppColors.textMuted),
      const SizedBox(width: 16),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
        ),
      ),
    ],
  );
}
