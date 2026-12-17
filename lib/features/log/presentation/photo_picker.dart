import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

typedef PickedPhoto = ({Uint8List bytes, String extension});

/// Opens camera or gallery; null when cancelled. Replaced by a fake in tests.
typedef PhotoPicker = Future<PickedPhoto?> Function({required bool camera});

final photoPickerProvider = Provider<PhotoPicker>((ref) {
  final picker = ImagePicker();
  return ({required camera}) async {
    // Downscale on the device: keeps files small (P09 size limit).
    final file = await picker.pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 85,
    );
    if (file == null) return null;
    final dot = file.name.lastIndexOf('.');
    final ext = dot < 0 ? 'jpg' : file.name.substring(dot + 1).toLowerCase();
    return (bytes: await file.readAsBytes(), extension: ext);
  };
});

/// Camera only where image_picker supports it (phones).
final cameraAvailableProvider = Provider<bool>(
  (ref) => ImagePicker().supportsImageSource(ImageSource.camera),
);
