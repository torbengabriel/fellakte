import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/calendar.dart';
import '../../../core/page_width.dart';
import '../../../l10n/app_localizations.dart';
import '../data/pets_controller.dart';
import '../model/pet.dart';
import 'pet_form_page.dart';
import 'pet_labels.dart';
import 'species_avatar.dart';

class PetsPage extends ConsumerWidget {
  const PetsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pets = ref.watch(petsProvider);

    return Scaffold(
      body: SafeArea(
        child: PageWidth(
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(petsProvider);
              // Errors are shown by the page itself.
              await ref.read(petsProvider.future).then((_) {}, onError: (_) {});
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                const _Header(),
                const SizedBox(height: 28),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.myPets,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ...switch (pets) {
                  AsyncValue(:final value?, hasError: false) => [
                    if (value.isEmpty) const _EmptyHint(),
                    for (final pet in value) _PetCard(pet),
                    const _AddPetCard(),
                  ],
                  AsyncValue(hasError: true, isLoading: false) => [
                    const _LoadingFailed(),
                  ],
                  _ => const [
                    Padding(
                      padding: EdgeInsets.all(48),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ],
                },
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      children: [
        SvgPicture.asset(
          'assets/logo.svg',
          height: 44,
          excludeFromSemantics: true,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            l10n.appTitle,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
        ),
        IconButton.filled(
          onPressed: () => PetFormPage.open(context),
          tooltip: l10n.addPet,
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.text,
            minimumSize: const Size.square(48),
          ),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

class _PetCard extends ConsumerWidget {
  const _PetCard(this.pet);

  final Pet pet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider)();

    return _Card(
      onTap: () => PetFormPage.open(context, pet: pet),
      child: Row(
        children: [
          SpeciesAvatar(pet.details.species),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pet.details.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.of(context).petSummary(pet.details, today),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

class _AddPetCard extends StatelessWidget {
  const _AddPetCard();

  @override
  Widget build(BuildContext context) => _Card(
    onTap: () => PetFormPage.open(context),
    child: Row(
      children: [
        const Padding(
          padding: EdgeInsets.all(8),
          child: CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.text,
            child: Icon(Icons.add),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            AppLocalizations.of(context).addPet,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(8), child: child),
      ),
    ),
  );
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.noPets,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.noPetsHint,
            style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _LoadingFailed extends ConsumerWidget {
  const _LoadingFailed();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.loadingFailed,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => ref.invalidate(petsProvider),
          child: Text(l10n.retry),
        ),
      ],
    );
  }
}
