import '../../../l10n/app_localizations.dart';
import '../model/dosage.dart';
import '../model/dose_amount.dart';
import '../model/medication.dart';

extension MedicationLabels on AppLocalizations {
  String dosageFormLabel(DosageForm form) => switch (form) {
    DosageForm.tablet => formTablet,
    DosageForm.capsule => formCapsule,
    DosageForm.drops => formDrops,
    DosageForm.liquid => formLiquid,
    DosageForm.powder => formPowder,
    DosageForm.paste => formPaste,
    DosageForm.ointment => formOintment,
    DosageForm.spray => formSpray,
    DosageForm.spotOn => formSpotOn,
    DosageForm.injection => formInjection,
    DosageForm.other => formOther,
  };

  String doseUnitLabel(DoseUnit unit) => switch (unit) {
    DoseUnit.piece => unitPiece,
    DoseUnit.drop => unitDrop,
    DoseUnit.milliliter => unitMilliliter,
    DoseUnit.milligram => unitMilligram,
    DoseUnit.gram => unitGram,
    DoseUnit.application => unitApplication(1),
  };

  /// For example "1/4 Tablette" or "2,5 ml".
  String doseLabel(MedicationDetails medication) {
    final MedicationDetails(:doseAmount, :doseUnit, :form) = medication;
    final amount = DoseAmount.format(
      doseAmount,
      asFraction: doseUnit == DoseUnit.piece,
    );
    // Up to one is singular in German: "1/2 Tablette", but "1 1/2 Tabletten".
    final count = doseAmount <= 1 ? 1 : 2;
    final unit = switch ((doseUnit, form)) {
      (DoseUnit.piece, DosageForm.tablet) => tablets(count),
      (DoseUnit.piece, DosageForm.capsule) => capsules(count),
      (DoseUnit.piece, DosageForm.spotOn) => pipettes(count),
      (DoseUnit.application, _) => unitApplication(count),
      _ => doseUnitLabel(doseUnit),
    };
    return '$amount $unit';
  }

  /// For example "Alle 4 Tage · 08:00, 20:00 Uhr".
  String scheduleLabel(MedicationDetails medication) => [
    intervalLabel(medication.intervalDays),
    if (medication.times.isNotEmpty) timesLabel(medication.times.join(', ')),
  ].join(' · ');
}
