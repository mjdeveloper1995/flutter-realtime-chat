import 'chat_user.dart';
import 'message.dart';

abstract interface class ChatRepository {
  /// Creates or updates the public profile of a signed-in user.
  Future<void> saveProfile(ChatUser user);

  /// Everyone except [currentUserId], sorted by name.
  Stream<List<ChatUser>> users({required String currentUserId});

  /// Messages of a 1:1 chat, oldest first.
  Stream<List<Message>> messages(String chatId);

  Future<void> sendMessage({
    required String chatId,
    required List<String> members,
    required String senderId,
    required String text,
  });

  /// Stable id for the chat between two users, the same from both sides.
  static String chatIdFor(String a, String b) {
    final ids = [a, b]..sort();
    return ids.join('_');
  }
}
