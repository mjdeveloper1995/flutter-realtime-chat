import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../features/chat/domain/chat_repository.dart';

/// A chat notification, received in the foreground or tapped by the user.
class ChatPush extends Equatable {
  const ChatPush({
    required this.chatId,
    required this.senderId,
    this.title,
    this.body,
  });

  final String chatId;
  final String senderId;
  final String? title;
  final String? body;

  static ChatPush? fromData(
    Map<String, dynamic> data, {
    String? title,
    String? body,
  }) {
    final chatId = data['chatId'];
    final senderId = data['senderId'];
    if (chatId is! String || senderId is! String) return null;
    return ChatPush(
      chatId: chatId,
      senderId: senderId,
      title: title,
      body: body,
    );
  }

  @override
  List<Object?> get props => [chatId, senderId, title, body];
}

/// Registers the device for push and exposes incoming notifications.
abstract interface class PushService {
  /// Asks for permission and saves this device's token for [userId].
  Future<void> start(String userId);

  /// Removes this device's token so [userId] stops getting pushes here.
  Future<void> stop(String userId);

  /// Notifications that arrive while the app is open.
  Stream<ChatPush> get foreground;

  /// Notifications the user tapped (from background or a cold start).
  Stream<ChatPush> get opened;
}

/// Uses classic FCM registration tokens, which the Cloud Function sends to
/// with the Admin SDK. firebase_messaging 17 marks the token APIs deprecated
/// in favour of the newer FID-based `register()` / `onRegistered`; switch once
/// the Admin SDK supports FID targets.
class FirebasePushService implements PushService {
  FirebasePushService(this._messaging, this._chats);

  final FirebaseMessaging _messaging;
  final ChatRepository _chats;
  final _opened = StreamController<ChatPush>.broadcast();
  StreamSubscription<String>? _tokenRefresh;
  StreamSubscription<RemoteMessage>? _openedSub;
  bool _checkedInitial = false;

  @override
  Future<void> start(String userId) async {
    final settings = await _messaging.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.denied) return;

    // iOS shows banners for foreground pushes only if asked to; we show our
    // own in-app banner instead, so keep the system one off.
    await _messaging.setForegroundNotificationPresentationOptions();

    // ignore: deprecated_member_use
    final token = await _messaging.getToken();
    if (token != null) await _chats.addPushToken(userId, token);
    await _tokenRefresh?.cancel();
    // ignore: deprecated_member_use
    _tokenRefresh = _messaging.onTokenRefresh.listen(
      (t) => _chats.addPushToken(userId, t),
    );

    _openedSub ??= FirebaseMessaging.onMessageOpenedApp.listen(_emitOpened);
    if (!_checkedInitial) {
      _checkedInitial = true;
      final initial = await _messaging.getInitialMessage();
      if (initial != null) _emitOpened(initial);
    }
  }

  @override
  Future<void> stop(String userId) async {
    await _tokenRefresh?.cancel();
    _tokenRefresh = null;
    // ignore: deprecated_member_use
    final token = await _messaging.getToken();
    if (token != null) await _chats.removePushToken(userId, token);
  }

  @override
  Stream<ChatPush> get foreground => FirebaseMessaging.onMessage
      .map(_toPush)
      .where((p) => p != null)
      .cast<ChatPush>();

  @override
  Stream<ChatPush> get opened => _opened.stream;

  void _emitOpened(RemoteMessage m) {
    final push = _toPush(m);
    if (push != null) _opened.add(push);
  }

  static ChatPush? _toPush(RemoteMessage m) => ChatPush.fromData(
    m.data,
    title: m.notification?.title,
    body: m.notification?.body,
  );
}
