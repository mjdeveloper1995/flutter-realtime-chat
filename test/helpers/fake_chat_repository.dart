import 'dart:async';

import 'package:flutter_realtime_chat/features/chat/domain/chat_repository.dart';
import 'package:flutter_realtime_chat/features/chat/domain/chat_user.dart';
import 'package:flutter_realtime_chat/features/chat/domain/message.dart';

/// In-memory [ChatRepository] for tests.
class FakeChatRepository implements ChatRepository {
  FakeChatRepository({List<ChatUser> users = const []})
    : _users = {for (final u in users) u.id: u};

  final Map<String, ChatUser> _users;
  final Map<String, List<Message>> _messages = {};
  final _changes = StreamController<void>.broadcast();
  int _nextId = 0;

  @override
  Future<void> saveProfile(ChatUser user) async {
    _users[user.id] = user;
    _changes.add(null);
  }

  @override
  Stream<List<ChatUser>> users({required String currentUserId}) => _watch(() {
    final list = _users.values.where((u) => u.id != currentUserId).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  });

  @override
  Stream<List<Message>> messages(String chatId) =>
      _watch(() => List.of(_messages[chatId] ?? const []));

  @override
  Future<void> sendMessage({
    required String chatId,
    required List<String> members,
    required String senderId,
    required String text,
  }) async {
    (_messages[chatId] ??= []).add(
      Message(
        id: '${_nextId++}',
        senderId: senderId,
        text: text,
        sentAt: DateTime(2026, 11, 29, 18, _nextId),
      ),
    );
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
