import 'package:equatable/equatable.dart';

class Message extends Equatable {
  const Message({
    required this.id,
    required this.senderId,
    required this.text,
    required this.sentAt,
    this.imageUrl,
  });

  final String id;
  final String senderId;

  /// Empty for photo messages.
  final String text;

  /// Download URL of a photo message.
  final String? imageUrl;

  /// `null` while the server timestamp is pending (message just sent).
  final DateTime? sentAt;

  bool get isImage => imageUrl != null;

  bool isMine(String userId) => senderId == userId;

  @override
  List<Object?> get props => [id, senderId, text, imageUrl, sentAt];
}
