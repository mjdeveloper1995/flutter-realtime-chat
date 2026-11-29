import 'package:flutter/widgets.dart';

/// Builds image providers for remote photos. Swappable so screenshots and
/// tests can render photos without network access.
ImageProvider Function(String url) networkImageProvider = NetworkImage.new;
