import '../../../core/calendar.dart';
import 'species.dart';

/// The editable data of a pet.
class PetDetails {
  const PetDetails({
    required this.name,
    required this.species,
    this.breed,
    this.dateOfBirth,
    this.chipNumber,
  });

  final String name;
  final Species species;
  final String? breed;
  final DateTime? dateOfBirth;
  final String? chipNumber;

  Map<String, Object?> toJson() => {
    'name': name,
    'species': species.name,
    'breed': breed,
    'dateOfBirth': switch (dateOfBirth) {
      final date? => toIsoDate(date),
      null => null,
    },
    'chipNumber': chipNumber,
  };
}

/// A pet as stored by the backend.
class Pet {
  const Pet({required this.id, required this.details, this.photoId});

  factory Pet.fromJson(Map<String, Object?> json) => Pet(
    id: json['id']! as String,
    photoId: json['photoId'] as String?,
    details: PetDetails(
      name: json['name']! as String,
      species: Species.fromApi(json['species']! as String),
      breed: json['breed'] as String?,
      dateOfBirth: parseDate(json['dateOfBirth']),
      chipNumber: json['chipNumber'] as String?,
    ),
  );

  final String id;
  final PetDetails details;

  /// Changes with every new photo. Null if there is none.
  final String? photoId;
}
