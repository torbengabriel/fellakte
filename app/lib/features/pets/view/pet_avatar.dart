import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/pet_repository.dart';
import '../model/pet.dart';
import 'species_avatar.dart';

/// The photo of a pet, or the track of its species if there is none.
class PetAvatar extends ConsumerWidget {
  const PetAvatar(this.pet, {super.key, this.size = 72});

  final Pet pet;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = SpeciesAvatar(pet.details.species, size: size);
    final url = ref.watch(petRepositoryProvider).photoUrl(pet);
    if (url == null) {
      return track;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.25),
      child: Image.network(
        '$url',
        width: size,
        height: size,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        frameBuilder: (_, image, frame, _) => frame == null ? track : image,
        errorBuilder: (_, _, _) => track,
      ),
    );
  }
}
