import 'dart:async';

import 'package:flutter_realtime_chat/core/push/push_service.dart';

class FakePushService implements PushService {
  final foregroundController = StreamController<ChatPush>.broadcast();
  final openedController = StreamController<ChatPush>.broadcast();
  final List<String> started = [];
  final List<String> stopped = [];

  @override
  Future<void> start(String userId) async => started.add(userId);

  @override
  Future<void> stop(String userId) async => stopped.add(userId);

  @override
  Stream<ChatPush> get foreground => foregroundController.stream;

  @override
  Stream<ChatPush> get opened => openedController.stream;
}
