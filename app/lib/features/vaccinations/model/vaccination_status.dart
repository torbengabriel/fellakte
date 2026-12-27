import '../../../core/calendar.dart';
import 'vaccination.dart';

enum VaccinationStatus {
  /// Protects, or the end of the protection is not known.
  valid,
  expiresSoon,
  expired,

  /// There is a newer vaccination with the same vaccine.
  replaced;

  /// The same notice period as in the reminders of the backend.
  static const noticeDays = 30;

  static VaccinationStatus of(
    Vaccination vaccination,
    List<Vaccination> record,
    DateTime today,
  ) {
    final details = vaccination.details;
    final vaccine = details.vaccine.toLowerCase();
    final isReplaced = record.any(
      (other) =>
          other.details.vaccine.toLowerCase() == vaccine &&
          other.details.vaccinatedOn.isAfter(details.vaccinatedOn),
    );

    return switch (details.validUntil) {
      _ when isReplaced => replaced,
      null => valid,
      final date when date.isBefore(today) => expired,
      final date when daysBetween(today, date) <= noticeDays => expiresSoon,
      _ => valid,
    };
  }
}
