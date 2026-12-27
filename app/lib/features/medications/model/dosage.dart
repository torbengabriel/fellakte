/// Forms of medication. The names match the values of the API.
enum DosageForm {
  tablet(DoseUnit.piece),
  capsule(DoseUnit.piece),
  drops(DoseUnit.drop),
  liquid(DoseUnit.milliliter),
  powder(DoseUnit.gram),
  paste(DoseUnit.gram),
  ointment(DoseUnit.application),
  spray(DoseUnit.application),
  spotOn(DoseUnit.piece),
  injection(DoseUnit.milliliter),
  other(DoseUnit.piece);

  const DosageForm(this.usualUnit);

  /// Suggested when this form is chosen.
  final DoseUnit usualUnit;
}

/// Units of a dose. The names match the values of the API.
enum DoseUnit { piece, drop, milliliter, milligram, gram, application }
