import 'package:image_picker/image_picker.dart';

import 'picked_image.dart';

enum ImageSourceType { camera, gallery }

/// Wraps the image picker so screens can be tested without plugins.
abstract interface class ImagePickerService {
  /// Returns `null` when the user cancels.
  Future<PickedImage?> pick(ImageSourceType source);
}

class DeviceImagePickerService implements ImagePickerService {
  DeviceImagePickerService([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<PickedImage?> pick(ImageSourceType source) async {
    final file = await _picker.pickImage(
      source: source == ImageSourceType.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
    );
    if (file == null) return null;
    return PickedImage(
      bytes: await file.readAsBytes(),
      mimeType: file.mimeType ?? _mimeFromName(file.name),
    );
  }

  static String _mimeFromName(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.gif')) return 'image/gif';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.heic')) return 'image/heic';
    return 'image/jpeg';
  }
}
