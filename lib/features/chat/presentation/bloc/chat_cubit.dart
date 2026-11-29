import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/chat_repository.dart';
import '../../domain/message.dart';

class ChatState extends Equatable {
  const ChatState({this.loading = true, this.messages = const []});

  final bool loading;
  final List<Message> messages;

  @override
  List<Object?> get props => [loading, messages];
}

/// One 1:1 conversation: streams messages and sends new ones.
class ChatCubit extends Cubit<ChatState> {
  ChatCubit(
    this._repository, {
    required this.currentUserId,
    required this.otherUserId,
  }) : chatId = ChatRepository.chatIdFor(currentUserId, otherUserId),
       super(const ChatState()) {
    _subscription = _repository
        .messages(chatId)
        .listen((m) => emit(ChatState(loading: false, messages: m)));
  }

  final ChatRepository _repository;
  final String currentUserId;
  final String otherUserId;
  final String chatId;
  late final StreamSubscription<List<Message>> _subscription;

  Future<void> send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    await _repository.sendMessage(
      chatId: chatId,
      members: [currentUserId, otherUserId],
      senderId: currentUserId,
      text: trimmed,
    );
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
