import 'package:equatable/equatable.dart';

/// Live, per-conversation state shared by both members.
class ChatMeta extends Equatable {
  const ChatMeta({this.typing = const {}, this.lastRead = const {}});

  /// Ids of members who are typing right now.
  final Set<String> typing;

  /// When each member last read the conversation.
  final Map<String, DateTime> lastRead;

  @override
  List<Object?> get props => [typing, lastRead];
}
