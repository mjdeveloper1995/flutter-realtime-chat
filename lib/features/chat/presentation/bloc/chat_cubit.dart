import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/chat_meta.dart';
import '../../domain/chat_repository.dart';
import '../../domain/chat_user.dart';
import '../../domain/message.dart';

class ChatState extends Equatable {
  const ChatState({
    this.loading = true,
    this.messages = const [],
    this.other,
    this.otherTyping = false,
    this.otherLastRead,
  });

  final bool loading;
  final List<Message> messages;

  /// Live profile of the other person (presence included).
  final ChatUser? other;
  final bool otherTyping;
  final DateTime? otherLastRead;

  /// Whether the other person has read [message].
  bool isRead(Message message) {
    final read = otherLastRead;
    final sent = message.sentAt;
    return read != null && sent != null && !read.isBefore(sent);
  }

  ChatState copyWith({
    bool? loading,
    List<Message>? messages,
    ChatUser? other,
    bool? otherTyping,
    DateTime? otherLastRead,
  }) => ChatState(
    loading: loading ?? this.loading,
    messages: messages ?? this.messages,
    other: other ?? this.other,
    otherTyping: otherTyping ?? this.otherTyping,
    otherLastRead: otherLastRead ?? this.otherLastRead,
  );

  @override
  List<Object?> get props => [
    loading,
    messages,
    other,
    otherTyping,
    otherLastRead,
  ];
}

/// One 1:1 conversation: messages, presence, typing and read receipts.
class ChatCubit extends Cubit<ChatState> {
  ChatCubit(
    this._repository, {
    required this.currentUserId,
    required this.otherUserId,
    this.typingTimeout = const Duration(seconds: 3),
  }) : chatId = ChatRepository.chatIdFor(currentUserId, otherUserId),
       super(const ChatState()) {
    _subscriptions.addAll([
      _repository.messages(chatId).listen(_onMessages),
      _repository.chatMeta(chatId).listen(_onMeta),
      _repository.user(otherUserId).listen((u) {
        if (u != null) emit(state.copyWith(other: u));
      }),
    ]);
  }

  final ChatRepository _repository;
  final String currentUserId;
  final String otherUserId;
  final String chatId;
  final Duration typingTimeout;
  final List<StreamSubscription<Object?>> _subscriptions = [];

  List<String> get _members => [currentUserId, otherUserId];

  Timer? _typingTimer;
  bool _iAmTyping = false;

  void _onMessages(List<Message> messages) {
    emit(state.copyWith(loading: false, messages: messages));
    final hasUnreadFromOther = messages.any((m) => !m.isMine(currentUserId));
    if (hasUnreadFromOther) {
      unawaited(
        _repository.markRead(
          chatId: chatId,
          members: _members,
          userId: currentUserId,
        ),
      );
    }
  }

  void _onMeta(ChatMeta meta) => emit(
    ChatState(
      loading: state.loading,
      messages: state.messages,
      other: state.other,
      otherTyping: meta.typing.contains(otherUserId),
      otherLastRead: meta.lastRead[otherUserId],
    ),
  );

  /// Call on every keystroke. Sends "typing" once, and clears it after
  /// [typingTimeout] without input.
  void onTextChanged(String text) {
    _typingTimer?.cancel();
    if (text.trim().isEmpty) {
      _setTyping(false);
      return;
    }
    _setTyping(true);
    _typingTimer = Timer(typingTimeout, () => _setTyping(false));
  }

  void _setTyping(bool typing) {
    if (_iAmTyping == typing) return;
    _iAmTyping = typing;
    unawaited(
      _repository.setTyping(
        chatId: chatId,
        members: _members,
        userId: currentUserId,
        typing: typing,
      ),
    );
  }

  Future<void> send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _typingTimer?.cancel();
    _iAmTyping = false;
    await _repository.sendMessage(
      chatId: chatId,
      members: _members,
      senderId: currentUserId,
      text: trimmed,
    );
  }

  @override
  Future<void> close() async {
    _typingTimer?.cancel();
    _setTyping(false);
    for (final s in _subscriptions) {
      await s.cancel();
    }
    return super.close();
  }
}
