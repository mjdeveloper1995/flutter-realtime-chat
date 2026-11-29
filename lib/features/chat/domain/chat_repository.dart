import '../../../core/media/picked_image.dart';
import 'chat_meta.dart';
import 'chat_user.dart';
import 'message.dart';

abstract interface class ChatRepository {
  /// Creates or updates the public profile of a signed-in user.
  Future<void> saveProfile(ChatUser user);

  /// Marks a user online or offline (and updates their last-seen time).
  Future<void> setPresence(String userId, {required bool online});

  /// Saves a device token so the backend can push to this user.
  Future<void> addPushToken(String userId, String token);

  Future<void> removePushToken(String userId, String token);

  /// Everyone except [currentUserId], sorted by name.
  Stream<List<ChatUser>> users({required String currentUserId});

  /// A single user's live profile, including presence.
  Stream<ChatUser?> user(String userId);

  /// Messages of a 1:1 chat, oldest first.
  Stream<List<Message>> messages(String chatId);

  /// Typing and read state of a chat.
  Stream<ChatMeta> chatMeta(String chatId);

  Future<void> sendMessage({
    required String chatId,
    required List<String> members,
    required String senderId,
    required String text,
  });

  /// Uploads [image] and posts it as a photo message.
  Future<void> sendImage({
    required String chatId,
    required List<String> members,
    required String senderId,
    required PickedImage image,
  });

  Future<void> setTyping({
    required String chatId,
    required List<String> members,
    required String userId,
    required bool typing,
  });

  Future<void> markRead({
    required String chatId,
    required List<String> members,
    required String userId,
  });

  /// Stable id for the chat between two users, the same from both sides.
  static String chatIdFor(String a, String b) {
    final ids = [a, b]..sort();
    return ids.join('_');
  }
}
