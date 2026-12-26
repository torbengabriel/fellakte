import '../../../l10n/app_localizations.dart';
import '../model/age.dart';
import '../model/pet.dart';
import '../model/species.dart';

extension PetLabels on AppLocalizations {
  String speciesLabel(Species species) => switch (species) {
    Species.dog => speciesDog,
    Species.cat => speciesCat,
    Species.bird => speciesBird,
    Species.reptile => speciesReptile,
    Species.horse => speciesHorse,
    Species.goat => speciesGoat,
    Species.smallMammal => speciesSmallMammal,
    Species.fish => speciesFish,
    Species.exotic => speciesExotic,
    Species.other => speciesOther,
  };

  String ageLabel(Age age) =>
      age.years > 0 ? ageYears(age.years) : ageMonths(age.months);

  /// Short description, e.g. "Dackel · 5 Jahre".
  String petSummary(PetDetails pet, DateTime today) => [
    pet.breed ?? speciesLabel(pet.species),
    if (pet.dateOfBirth case final birth?) ageLabel(Age.between(birth, today)),
  ].join(' · ');
}
