import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/widgets/choice_input.dart';
import '../../../l10n/app_localizations.dart';
import '../model/appointment.dart';

/// The photos of an appointment: those already stored, then the new ones.
class AppointmentPhotosInput extends StatelessWidget {
  const AppointmentPhotosInput({
    super.key,
    required this.storedUrls,
    required this.newPhotos,
    required this.onAdd,
    required this.onRemoveStored,
    required this.onRemoveNew,
  });

  final List<Uri> storedUrls;
  final List<Uint8List> newPhotos;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemoveStored;
  final ValueChanged<int> onRemoveNew;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = storedUrls.length + newPhotos.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        InputLabel(l10n.photos),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final (i, url) in storedUrls.indexed)
              _Thumbnail(
                NetworkImage('$url'),
                onRemove: () => onRemoveStored(i),
              ),
            for (final (i, photo) in newPhotos.indexed)
              _Thumbnail(MemoryImage(photo), onRemove: () => onRemoveNew(i)),
            if (count < Appointment.maxPhotos)
              Tooltip(
                message: l10n.addPhoto,
                child: Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onAdd,
                    child: const SizedBox.square(
                      dimension: _Thumbnail.size,
                      child: Icon(Icons.add_a_photo_outlined),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail(this.image, {required this.onRemove});

  static const size = 96.0;

  final ImageProvider image;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Semantics(
            button: true,
            label: l10n.showPhoto,
            child: GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  fullscreenDialog: true,
                  builder: (_) => _PhotoPage(image),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ColoredBox(
                  color: AppColors.surface,
                  child: Image(
                    image: image,
                    fit: BoxFit.cover,
                    errorBuilder: _buildError,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: IconButton.filled(
              onPressed: onRemove,
              tooltip: l10n.removePhoto,
              iconSize: 16,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.text,
                foregroundColor: AppColors.background,
                fixedSize: const Size.square(28),
                minimumSize: const Size.square(28),
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.close),
            ),
          ),
        ],
      ),
    );
  }
}

/// The whole photo. It can be enlarged, e.g. to read a report.
class _PhotoPage extends StatelessWidget {
  const _PhotoPage(this.image);

  final ImageProvider image;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
    ),
    body: SafeArea(
      child: InteractiveViewer(
        maxScale: 6,
        child: Center(
          child: Image(image: image, errorBuilder: _buildError),
        ),
      ),
    ),
  );
}

Widget _buildError(BuildContext _, Object _, StackTrace? _) => const Center(
  child: Icon(Icons.broken_image_outlined, color: AppColors.textMuted),
);
