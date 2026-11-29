import 'package:equatable/equatable.dart';

class Message extends Equatable {
  const Message({
    required this.id,
    required this.senderId,
    required this.text,
    required this.sentAt,
  });

  final String id;
  final String senderId;
  final String text;

  /// `null` while the server timestamp is pending (message just sent).
  final DateTime? sentAt;

  bool isMine(String userId) => senderId == userId;

  @override
  List<Object?> get props => [id, senderId, text, sentAt];
}
