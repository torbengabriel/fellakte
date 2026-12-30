import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'core/app_theme.dart';
import 'features/appointments/data/appointments_provider.dart';
import 'features/appointments/view/appointments_page.dart';
import 'features/pets/data/pets_controller.dart';
import 'features/pets/view/pets_page.dart';
import 'features/reminders/data/reminders_controller.dart';
import 'features/reminders/view/reminders_page.dart';
import 'features/settings/view/settings_page.dart';
import 'features/weather/data/weather_repository.dart';
import 'l10n/app_localizations.dart';

/// The main pages with the navigation bar below.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  late final AppLifecycleListener _lifecycle;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // It may be another day by now, or somebody else changed something.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        ref.invalidate(petsProvider);
        ref.invalidate(remindersProvider);
        ref.invalidate(appointmentsProvider);
        ref.invalidate(weatherProvider);
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final openDoses = ref.watch(remindersProvider).value?.openDoses ?? 0;

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          for (final (i, page) in const [
            PetsPage(),
            RemindersPage(),
            AppointmentsPage(),
            SettingsPage(),
          ].indexed)
            // Animations on hidden pages would only use up the battery.
            TickerMode(enabled: i == _index, child: page),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.surface, width: 2)),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (index) => setState(() => _index = index),
          destinations: [
            NavigationDestination(
              icon: const _PawIcon(AppColors.textMuted),
              selectedIcon: const _PawIcon(AppColors.primary),
              label: l10n.pets,
            ),
            NavigationDestination(
              icon: Badge.count(
                count: openDoses,
                isLabelVisible: openDoses > 0,
                child: const Icon(Icons.medication_outlined),
              ),
              label: l10n.medicationPlan,
            ),
            NavigationDestination(
              icon: const Icon(Icons.calendar_month_outlined),
              label: l10n.appointments,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              label: l10n.settings,
            ),
          ],
        ),
      ),
    );
  }
}

class _PawIcon extends StatelessWidget {
  const _PawIcon(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/tracks/paw.svg',
    height: 24,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    excludeFromSemantics: true,
  );
}
