import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/widgets/photo_menu.dart';
import '../../../l10n/app_localizations.dart';
import '../data/pets_controller.dart';
import '../data/photo_picker.dart';
import '../model/pet.dart';
import 'pet_avatar.dart';

/// Shows the photo of a pet. Tap it to take, choose or remove one.
class PetPhotoButton extends ConsumerStatefulWidget {
  const PetPhotoButton(this.pet, {super.key});

  final Pet pet;

  @override
  ConsumerState<PetPhotoButton> createState() => _PetPhotoButtonState();
}

class _PetPhotoButtonState extends ConsumerState<PetPhotoButton> {
  static const _size = 88.0;

  /// Sharp enough for every screen in the app, and quick to load.
  static const _maxPhotoSize = 1024.0;

  bool _busy = false;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    label: AppLocalizations.of(context).changePhoto,
    child: GestureDetector(
      onTap: _busy ? null : _openMenu,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          PetAvatar(widget.pet, size: _size),
          Positioned(
            right: -6,
            bottom: -6,
            child: CircleAvatar(
              radius: 17,
              backgroundColor: AppColors.background,
              child: CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                child: _busy
                    ? const SizedBox.square(
                        dimension: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.background,
                        ),
                      )
                    : const Icon(Icons.photo_camera_outlined, size: 16),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> _openMenu() async {
    final choice = await showPhotoMenu(
      context,
      canRemove: widget.pet.photoId != null,
    );
    if (choice != null && mounted) {
      await _run(choice);
    }
  }

  Future<void> _run(PhotoMenuChoice choice) async {
    final messenger = ScaffoldMessenger.of(context);
    final errorMessage = AppLocalizations.of(context).photoFailed;

    setState(() => _busy = true);
    try {
      await switch (choice) {
        PhotoMenuChoice.takePhoto => _change(PhotoSource.camera),
        PhotoMenuChoice.chooseFromLibrary => _change(PhotoSource.library),
        PhotoMenuChoice.remove =>
          ref.read(petsProvider.notifier).removePhoto(widget.pet.id),
      };
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage)));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _change(PhotoSource source) async {
    final pets = ref.read(petsProvider.notifier);
    final photo = await ref
        .read(photoPickerProvider)
        .pick(source, maxSize: _maxPhotoSize);
    if (photo != null) {
      await pets.changePhoto(widget.pet.id, photo);
    }
  }
}
