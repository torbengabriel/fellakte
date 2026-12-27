import '../../../core/calendar.dart';

/// The editable data of a vaccination.
class VaccinationDetails {
  const VaccinationDetails({
    required this.vaccine,
    required this.vaccinatedOn,
    this.validUntil,
    this.veterinarian,
    this.batchNumber,
  });

  final String vaccine;
  final DateTime vaccinatedOn;

  /// Last day of protection, if known.
  final DateTime? validUntil;

  final String? veterinarian;
  final String? batchNumber;

  Map<String, Object?> toJson() => {
    'vaccine': vaccine,
    'vaccinatedOn': toIsoDate(vaccinatedOn),
    'validUntil': switch (validUntil) {
      final date? => toIsoDate(date),
      null => null,
    },
    'veterinarian': veterinarian,
    'batchNumber': batchNumber,
  };
}

/// A vaccination as stored by the backend.
class Vaccination {
  const Vaccination({required this.id, required this.details});

  factory Vaccination.fromJson(Map<String, Object?> json) => Vaccination(
    id: json['id']! as String,
    details: VaccinationDetails(
      vaccine: json['vaccine']! as String,
      vaccinatedOn: parseDate(json['vaccinatedOn'])!,
      validUntil: parseDate(json['validUntil']),
      veterinarian: json['veterinarian'] as String?,
      batchNumber: json['batchNumber'] as String?,
    ),
  );

  final String id;
  final VaccinationDetails details;
}
