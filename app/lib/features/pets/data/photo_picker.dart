import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

final photoPickerProvider = Provider<PhotoPicker>(
  (ref) => DevicePhotoPicker(ImagePicker()),
);

enum PhotoSource { camera, library }

abstract interface class PhotoPicker {
  /// Returns null if the user cancels.
  Future<Uint8List?> pick(PhotoSource source);
}

class DevicePhotoPicker implements PhotoPicker {
  const DevicePhotoPicker(this._picker);

  /// Sharp enough for every screen in the app, and quick to load.
  static const _maxSize = 1024.0;
  static const _quality = 85;

  final ImagePicker _picker;

  @override
  Future<Uint8List?> pick(PhotoSource source) async {
    final file = await _picker.pickImage(
      source: switch (source) {
        PhotoSource.camera => ImageSource.camera,
        PhotoSource.library => ImageSource.gallery,
      },
      maxWidth: _maxSize,
      maxHeight: _maxSize,
      imageQuality: _quality,
      // Not needed, and it would ask for access to the whole library.
      requestFullMetadata: false,
    );
    return file?.readAsBytes();
  }
}
