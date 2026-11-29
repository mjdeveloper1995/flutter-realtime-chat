import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// An image chosen by the user, ready to upload.
class PickedImage extends Equatable {
  const PickedImage({required this.bytes, required this.mimeType});

  final Uint8List bytes;
  final String mimeType;

  String get extension => switch (mimeType) {
    'image/png' => 'png',
    'image/gif' => 'gif',
    'image/webp' => 'webp',
    'image/heic' => 'heic',
    _ => 'jpg',
  };

  @override
  List<Object?> get props => [bytes.length, mimeType];
}
