import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

enum PhotoMenuChoice { takePhoto, chooseFromLibrary, remove }

/// Asks where a photo should come from. Returns null if the user cancels.
Future<PhotoMenuChoice?> showPhotoMenu(
  BuildContext context, {
  bool canRemove = false,
}) {
  final l10n = AppLocalizations.of(context);

  return showModalBottomSheet<PhotoMenuChoice>(
    context: context,
    showDragHandle: true,
    builder: (_) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ChoiceTile(
            PhotoMenuChoice.takePhoto,
            icon: Icons.photo_camera_outlined,
            label: l10n.takePhoto,
          ),
          _ChoiceTile(
            PhotoMenuChoice.chooseFromLibrary,
            icon: Icons.photo_library_outlined,
            label: l10n.choosePhoto,
          ),
          if (canRemove)
            _ChoiceTile(
              PhotoMenuChoice.remove,
              icon: Icons.delete_outline,
              label: l10n.removePhoto,
            ),
          const SizedBox(height: 12),
        ],
      ),
    ),
  );
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile(this.choice, {required this.icon, required this.label});

  final PhotoMenuChoice choice;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(label),
    onTap: () => Navigator.of(context).pop(choice),
  );
}
