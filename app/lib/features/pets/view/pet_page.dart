import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/calendar.dart';
import '../../../core/page_width.dart';
import '../../../l10n/app_localizations.dart';
import '../../medications/data/medications_controller.dart';
import '../../medications/view/medications_section.dart';
import '../../vaccinations/data/vaccinations_controller.dart';
import '../../vaccinations/view/vaccinations_section.dart';
import '../data/pets_controller.dart';
import '../model/pet.dart';
import 'pet_form_page.dart';
import 'pet_labels.dart';
import 'species_avatar.dart';

/// Everything about one pet.
class PetPage extends ConsumerWidget {
  const PetPage(this.initialPet, {super.key});

  /// The pet as it was when the page was opened.
  final Pet initialPet;

  static Future<void> open(BuildContext context, Pet pet) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => PetPage(pet)));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = initialPet.id;
    final pet =
        ref
            .watch(petsProvider)
            .value
            ?.where((pet) => pet.id == id)
            .firstOrNull ??
        initialPet;

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () => PetFormPage.open(context, pet: pet),
            tooltip: AppLocalizations.of(context).editPet,
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: PageWidth(
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(petsProvider);
              ref.invalidate(vaccinationsProvider(id));
              ref.invalidate(medicationsProvider(id));
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                _PetHeader(pet.details),
                const SizedBox(height: 28),
                MedicationsSection(petId: id),
                const SizedBox(height: 24),
                VaccinationsSection(petId: id),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PetHeader extends ConsumerWidget {
  const _PetHeader(this.pet);

  final PetDetails pet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    const detailStyle = TextStyle(fontSize: 15, color: AppColors.textMuted);

    return Row(
      children: [
        SpeciesAvatar(pet.species, size: 88),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Semantics(
                header: true,
                child: Text(
                  pet.name,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              Text(
                l10n.petSummary(pet, ref.watch(todayProvider)()),
                style: detailStyle,
              ),
              if (pet.chipNumber case final number?)
                Text(l10n.chipNumberLabel(number), style: detailStyle),
            ],
          ),
        ),
      ],
    );
  }
}
