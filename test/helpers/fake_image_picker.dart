import 'dart:typed_data';

import 'package:flutter_realtime_chat/core/media/image_picker_service.dart';
import 'package:flutter_realtime_chat/core/media/picked_image.dart';

class FakeImagePicker implements ImagePickerService {
  FakeImagePicker({this.result});

  PickedImage? result;
  final List<ImageSourceType> requests = [];

  static final sample = PickedImage(
    bytes: Uint8List.fromList([1, 2, 3]),
    mimeType: 'image/png',
  );

  @override
  Future<PickedImage?> pick(ImageSourceType source) async {
    requests.add(source);
    return result;
  }
}
