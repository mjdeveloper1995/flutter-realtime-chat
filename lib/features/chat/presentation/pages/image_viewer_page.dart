import 'package:flutter/material.dart';

import '../../../../core/media/network_image.dart';

/// Full-screen, zoomable photo.
class ImageViewerPage extends StatelessWidget {
  const ImageViewerPage({required this.url, super.key});

  final String url;

  static Future<void> open(BuildContext context, String url) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => ImageViewerPage(url: url)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: InteractiveViewer(
          maxScale: 5,
          child: Hero(
            tag: url,
            child: Image(image: networkImageProvider(url)),
          ),
        ),
      ),
    );
  }
}
