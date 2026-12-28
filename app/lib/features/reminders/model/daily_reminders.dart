import '../../../core/calendar.dart';
import '../../medications/model/dosage.dart';

/// What matters today, for all pets.
class DailyReminders {
  const DailyReminders({
    required this.date,
    this.doses = const [],
    this.vaccinations = const [],
  });

  factory DailyReminders.fromJson(Map<String, Object?> json) => DailyReminders(
    date: parseDate(json['date'])!,
    doses: [
      for (final item in json['medications']! as List<Object?>)
        DoseReminder.fromJson(item! as Map<String, Object?>),
    ],
    vaccinations: [
      for (final item in json['vaccinations']! as List<Object?>)
        VaccinationReminder.fromJson(item! as Map<String, Object?>),
    ],
  );

  /// Today according to the backend.
  final DateTime date;

  /// Sorted by time.
  final List<DoseReminder> doses;

  final List<VaccinationReminder> vaccinations;

  int get openDoses => doses.where((dose) => !dose.isGiven).length;

  /// Whether the medication is due today and every dose was given.
  bool isDone(String medicationId) {
    final own = doses.where((dose) => dose.medicationId == medicationId);
    return own.isNotEmpty && own.every((dose) => dose.isGiven);
  }
}

/// One dose that is due today.
class DoseReminder {
  const DoseReminder({
    required this.petId,
    required this.petName,
    required this.medicationId,
    required this.name,
    required this.form,
    required this.doseAmount,
    required this.doseUnit,
    this.time,
    this.givenAt,
  });

  factory DoseReminder.fromJson(Map<String, Object?> json) => DoseReminder(
    petId: json['petId']! as String,
    petName: json['petName']! as String,
    medicationId: json['medicationId']! as String,
    name: json['name']! as String,
    form: DosageForm.values.byName(json['form']! as String),
    doseAmount: (json['doseAmount']! as num).toDouble(),
    doseUnit: DoseUnit.values.byName(json['doseUnit']! as String),
    time: json['time'] as String?,
    givenAt: switch (json['givenAt']) {
      final String moment => DateTime.parse(moment).toLocal(),
      _ => null,
    },
  );

  final String petId;
  final String petName;
  final String medicationId;
  final String name;
  final DosageForm form;
  final double doseAmount;
  final DoseUnit doseUnit;

  /// Scheduled time as "HH:mm", or null if the time does not matter.
  final String? time;

  /// When the dose was given, or null if it is still open.
  final DateTime? givenAt;

  bool get isGiven => givenAt != null;
}

/// A vaccination that has expired or will expire soon.
class VaccinationReminder {
  const VaccinationReminder({
    required this.petId,
    required this.petName,
    required this.vaccine,
    required this.validUntil,
    required this.isExpired,
  });

  factory VaccinationReminder.fromJson(Map<String, Object?> json) =>
      VaccinationReminder(
        petId: json['petId']! as String,
        petName: json['petName']! as String,
        vaccine: json['vaccine']! as String,
        validUntil: parseDate(json['validUntil'])!,
        isExpired: json['isExpired']! as bool,
      );

  final String petId;
  final String petName;
  final String vaccine;
  final DateTime validUntil;
  final bool isExpired;
}
