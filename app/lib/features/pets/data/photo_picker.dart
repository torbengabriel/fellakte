import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

final photoPickerProvider = Provider<PhotoPicker>(
  (ref) => DevicePhotoPicker(ImagePicker()),
);

enum PhotoSource { camera, library }

abstract interface class PhotoPicker {
  /// Returns null if the user cancels. The longer side has at most [maxSize]
  /// pixels.
  Future<Uint8List?> pick(PhotoSource source, {required double maxSize});
}

class DevicePhotoPicker implements PhotoPicker {
  const DevicePhotoPicker(this._picker);

  static const _quality = 85;

  final ImagePicker _picker;

  @override
  Future<Uint8List?> pick(PhotoSource source, {required double maxSize}) async {
    final file = await _picker.pickImage(
      source: switch (source) {
        PhotoSource.camera => ImageSource.camera,
        PhotoSource.library => ImageSource.gallery,
      },
      maxWidth: maxSize,
      maxHeight: maxSize,
      imageQuality: _quality,
      // Not needed, and it would ask for access to the whole library.
      requestFullMetadata: false,
    );
    return file?.readAsBytes();
  }
}
