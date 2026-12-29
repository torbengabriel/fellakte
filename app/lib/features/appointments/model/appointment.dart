import '../../../core/calendar.dart';

/// The editable data of an appointment.
class AppointmentDetails {
  const AppointmentDetails({
    required this.reason,
    required this.date,
    this.time,
    this.veterinarian,
    this.notes,
  });

  final String reason;
  final DateTime date;

  /// As "HH:mm", or null if it is not known.
  final String? time;

  final String? veterinarian;
  final String? notes;

  Map<String, Object?> toJson() => {
    'reason': reason,
    'date': toIsoDate(date),
    'time': time,
    'veterinarian': veterinarian,
    'notes': notes,
  };
}

/// An appointment as stored by the backend.
class Appointment {
  const Appointment({
    required this.id,
    required this.petId,
    required this.details,
    this.photoIds = const [],
  });

  factory Appointment.fromJson(Map<String, Object?> json) => Appointment(
    id: json['id']! as String,
    petId: json['petId']! as String,
    details: AppointmentDetails(
      reason: json['reason']! as String,
      date: parseDate(json['date'])!,
      time: json['time'] as String?,
      veterinarian: json['veterinarian'] as String?,
      notes: json['notes'] as String?,
    ),
    photoIds: (json['photoIds']! as List<Object?>).cast<String>(),
  );

  /// The backend accepts no more than this.
  static const maxPhotos = 10;

  final String id;
  final String petId;
  final AppointmentDetails details;
  final List<String> photoIds;
}

/// Appointments in the order they are interesting: the next one first, then
/// the past, starting with the latest.
class AppointmentSchedule {
  /// [appointments] must be in the order of time.
  AppointmentSchedule(List<Appointment> appointments, DateTime today)
    : upcoming = [
        for (final item in appointments)
          if (!item.details.date.isBefore(today)) item,
      ],
      past = [
        for (final item in appointments.reversed)
          if (item.details.date.isBefore(today)) item,
      ];

  final List<Appointment> upcoming;
  final List<Appointment> past;

  List<Appointment> get all => [...upcoming, ...past];
}
