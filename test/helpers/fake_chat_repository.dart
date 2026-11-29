import 'dart:async';

import 'package:flutter_realtime_chat/core/media/picked_image.dart';
import 'package:flutter_realtime_chat/features/chat/domain/chat_meta.dart';
import 'package:flutter_realtime_chat/features/chat/domain/chat_repository.dart';
import 'package:flutter_realtime_chat/features/chat/domain/chat_user.dart';
import 'package:flutter_realtime_chat/features/chat/domain/message.dart';

/// In-memory [ChatRepository] for tests.
class FakeChatRepository implements ChatRepository {
  FakeChatRepository({List<ChatUser> users = const [], DateTime? now})
    : _users = {for (final u in users) u.id: u},
      _now = now ?? DateTime(2026, 11, 29, 18);

  final Map<String, ChatUser> _users;
  final Map<String, List<Message>> _messages = {};
  final Map<String, Set<String>> _typing = {};
  final Map<String, Map<String, DateTime>> _lastRead = {};
  final _changes = StreamController<void>.broadcast();
  DateTime _now;

  /// Every setTyping call, for assertions.
  final List<bool> typingCalls = [];

  DateTime _tick() => _now = _now.add(const Duration(seconds: 1));

  @override
  Future<void> saveProfile(ChatUser user) async {
    final old = _users[user.id];
    _users[user.id] = ChatUser(
      id: user.id,
      name: user.name,
      email: user.email,
      online: old?.online ?? false,
      lastSeen: old?.lastSeen,
    );
    _changes.add(null);
  }

  @override
  Future<void> setPresence(String userId, {required bool online}) async {
    final u = _users[userId];
    if (u == null) return;
    _users[userId] = ChatUser(
      id: u.id,
      name: u.name,
      email: u.email,
      online: online,
      lastSeen: _tick(),
    );
    _changes.add(null);
  }

  ChatUser? userById(String id) => _users[id];

  /// Adds a message directly, for demo data.
  void seedMessage(
    String chatId, {
    required String senderId,
    required DateTime sentAt,
    String text = '',
    String? imageUrl,
  }) {
    final list = _messages[chatId] ??= [];
    list.add(
      Message(
        id: '${list.length}',
        senderId: senderId,
        text: text,
        imageUrl: imageUrl,
        sentAt: sentAt,
      ),
    );
  }

  /// Sets when [userId] last read [chatId], for demo data.
  void seedLastRead(String chatId, String userId, DateTime at) =>
      (_lastRead[chatId] ??= {})[userId] = at;

  final Map<String, Set<String>> pushTokens = {};

  @override
  Future<void> addPushToken(String userId, String token) async =>
      (pushTokens[userId] ??= {}).add(token);

  @override
  Future<void> removePushToken(String userId, String token) async =>
      pushTokens[userId]?.remove(token);

  @override
  Stream<List<ChatUser>> users({required String currentUserId}) => _watch(() {
    final list = _users.values.where((u) => u.id != currentUserId).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  });

  @override
  Stream<ChatUser?> user(String userId) => _watch(() => _users[userId]);

  @override
  Stream<List<Message>> messages(String chatId) =>
      _watch(() => List.of(_messages[chatId] ?? const []));

  @override
  Stream<ChatMeta> chatMeta(String chatId) => _watch(
    () => ChatMeta(
      typing: Set.of(_typing[chatId] ?? const {}),
      lastRead: Map.of(_lastRead[chatId] ?? const {}),
    ),
  );

  @override
  Future<void> sendMessage({
    required String chatId,
    required List<String> members,
    required String senderId,
    required String text,
  }) async {
    final list = _messages[chatId] ??= [];
    list.add(
      Message(
        id: '${list.length}',
        senderId: senderId,
        text: text,
        sentAt: _tick(),
      ),
    );
    _typing[chatId]?.remove(senderId);
    _changes.add(null);
  }

  /// Set to make the next [sendImage] fail.
  bool failNextUpload = false;

  @override
  Future<void> sendImage({
    required String chatId,
    required List<String> members,
    required String senderId,
    required PickedImage image,
  }) async {
    if (failNextUpload) {
      failNextUpload = false;
      throw Exception('upload failed');
    }
    final list = _messages[chatId] ??= [];
    list.add(
      Message(
        id: '${list.length}',
        senderId: senderId,
        text: '',
        imageUrl: 'https://example.com/photo-${list.length}.${image.extension}',
        sentAt: _tick(),
      ),
    );
    _changes.add(null);
  }

  @override
  Future<void> setTyping({
    required String chatId,
    required List<String> members,
    required String userId,
    required bool typing,
  }) async {
    typingCalls.add(typing);
    final set = _typing[chatId] ??= {};
    typing ? set.add(userId) : set.remove(userId);
    _changes.add(null);
  }

  @override
  Future<void> markRead({
    required String chatId,
    required List<String> members,
    required String userId,
  }) async {
    final current = _lastRead[chatId]?[userId];
    final latest = _messages[chatId]?.last.sentAt;
    if (current != null && latest != null && !current.isBefore(latest)) {
      return; // already up to date; avoids an endless update loop
    }
    (_lastRead[chatId] ??= {})[userId] = _tick();
    _changes.add(null);
  }

  Stream<T> _watch<T>(T Function() read) {
    late final StreamController<T> controller;
    StreamSubscription<void>? sub;
    controller = StreamController<T>(
      onListen: () {
        controller.add(read());
        sub = _changes.stream.listen((_) => controller.add(read()));
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }
}
