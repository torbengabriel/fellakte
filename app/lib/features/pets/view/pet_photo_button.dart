import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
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

enum _Action { takePhoto, chooseFromLibrary, remove }

class _PetPhotoButtonState extends ConsumerState<PetPhotoButton> {
  static const _size = 88.0;

  bool _busy = false;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    label: AppLocalizations.of(context).changePhoto,
    child: GestureDetector(
      onTap: _busy ? null : _chooseAction,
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

  Future<void> _chooseAction() async {
    final l10n = AppLocalizations.of(context);
    final action = await showModalBottomSheet<_Action>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ActionTile(
              _Action.takePhoto,
              icon: Icons.photo_camera_outlined,
              label: l10n.takePhoto,
            ),
            _ActionTile(
              _Action.chooseFromLibrary,
              icon: Icons.photo_library_outlined,
              label: l10n.choosePhoto,
            ),
            if (widget.pet.photoId != null)
              _ActionTile(
                _Action.remove,
                icon: Icons.delete_outline,
                label: l10n.removePhoto,
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (action != null && mounted) {
      await _run(action);
    }
  }

  Future<void> _run(_Action action) async {
    final messenger = ScaffoldMessenger.of(context);
    final errorMessage = AppLocalizations.of(context).photoFailed;

    setState(() => _busy = true);
    try {
      await switch (action) {
        _Action.takePhoto => _change(PhotoSource.camera),
        _Action.chooseFromLibrary => _change(PhotoSource.library),
        _Action.remove =>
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
    final photo = await ref.read(photoPickerProvider).pick(source);
    if (photo != null) {
      await pets.changePhoto(widget.pet.id, photo);
    }
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile(this.action, {required this.icon, required this.label});

  final _Action action;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(label),
    onTap: () => Navigator.of(context).pop(action),
  );
}
