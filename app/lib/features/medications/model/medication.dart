import '../../../core/calendar.dart';
import 'dosage.dart';

/// The editable data of a medication.
class MedicationDetails {
  const MedicationDetails({
    required this.name,
    required this.form,
    required this.doseAmount,
    required this.doseUnit,
    required this.intervalDays,
    required this.startsOn,
    this.times = const [],
    this.endsOn,
  });

  final String name;
  final DosageForm form;

  /// Amount per intake.
  final double doseAmount;

  final DoseUnit doseUnit;

  /// Days from one intake day to the next: 1 is daily, 2 is every other day.
  final int intervalDays;

  /// Times on each intake day as "HH:mm". Empty if the time does not matter.
  final List<String> times;

  /// First intake day. The interval is counted from here.
  final DateTime startsOn;

  /// Last possible intake day, or null for long-term medication.
  final DateTime? endsOn;

  /// The first intake day that is not before [day], or null if the plan is over.
  DateTime? nextIntakeDay(DateTime day) {
    final daysSinceStart = daysBetween(startsOn, day);
    final intervals = daysSinceStart <= 0
        ? 0
        : (daysSinceStart / intervalDays).ceil();
    final next = addDays(startsOn, intervals * intervalDays);
    return switch (endsOn) {
      final end? when next.isAfter(end) => null,
      _ => next,
    };
  }

  Map<String, Object?> toJson() => {
    'name': name,
    'form': form.name,
    'doseAmount': doseAmount,
    'doseUnit': doseUnit.name,
    'intervalDays': intervalDays,
    'times': times,
    'startsOn': toIsoDate(startsOn),
    'endsOn': switch (endsOn) {
      final date? => toIsoDate(date),
      null => null,
    },
  };
}

/// A medication as stored by the backend.
class Medication {
  const Medication({required this.id, required this.details});

  /// Unknown forms and units are errors on purpose: a wrong dose is dangerous.
  factory Medication.fromJson(Map<String, Object?> json) => Medication(
    id: json['id']! as String,
    details: MedicationDetails(
      name: json['name']! as String,
      form: DosageForm.values.byName(json['form']! as String),
      doseAmount: (json['doseAmount']! as num).toDouble(),
      doseUnit: DoseUnit.values.byName(json['doseUnit']! as String),
      intervalDays: json['intervalDays']! as int,
      times: (json['times']! as List<Object?>).cast<String>(),
      startsOn: parseDate(json['startsOn'])!,
      endsOn: parseDate(json['endsOn']),
    ),
  );

  final String id;
  final MedicationDetails details;
}
