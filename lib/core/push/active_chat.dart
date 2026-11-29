import 'package:flutter/foundation.dart';

/// The chat currently on screen, so we don't notify about it.
class ActiveChat extends ValueNotifier<String?> {
  ActiveChat() : super(null);
}
