import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

import '../../../core/media/picked_image.dart';

import '../domain/chat_meta.dart';
import '../domain/chat_repository.dart';
import '../domain/chat_user.dart';
import '../domain/message.dart';

/// Firestore layout:
/// - `users/{uid}`: { name, nameLower, email, online, lastSeen, fcmTokens }
/// - `chats/{chatId}`: { members, lastMessage, updatedAt, typing, lastRead }
/// - `chats/{chatId}/messages/{id}`: { senderId, text, imageUrl?, sentAt }
///
/// Photos are stored in Cloud Storage at `chat_images/{chatId}/{uuid}.{ext}`.
class FirestoreChatRepository implements ChatRepository {
  FirestoreChatRepository(this._db, this._storage);

  final FirebaseFirestore _db;
  final FirebaseStorage _storage;
  static const _uuid = Uuid();

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _chats =>
      _db.collection('chats');

  @override
  Future<void> saveProfile(ChatUser user) => _users.doc(user.id).set({
    'name': user.name,
    'nameLower': user.name.toLowerCase(),
    'email': user.email,
  }, SetOptions(merge: true));

  @override
  Future<void> setPresence(String userId, {required bool online}) =>
      _users.doc(userId).set({
        'online': online,
        'lastSeen': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  @override
  Future<void> addPushToken(String userId, String token) =>
      _users.doc(userId).set({
        'fcmTokens': FieldValue.arrayUnion([token]),
      }, SetOptions(merge: true));

  @override
  Future<void> removePushToken(String userId, String token) =>
      _users.doc(userId).set({
        'fcmTokens': FieldValue.arrayRemove([token]),
      }, SetOptions(merge: true));

  @override
  Stream<List<ChatUser>> users({required String currentUserId}) => _users
      .orderBy('nameLower')
      .snapshots()
      .map(
        (snap) => snap.docs
            .where((d) => d.id != currentUserId)
            .map((d) => _toUser(d.id, d.data()))
            .toList(),
      );

  @override
  Stream<ChatUser?> user(String userId) => _users
      .doc(userId)
      .snapshots()
      .map((d) => d.exists ? _toUser(d.id, d.data()!) : null);

  @override
  Stream<List<Message>> messages(String chatId) => _chats
      .doc(chatId)
      .collection('messages')
      .orderBy('sentAt')
      .snapshots(includeMetadataChanges: true)
      .map(
        (snap) => snap.docs.map((d) {
          // `sentAt` is null until the server confirms the write.
          final data = d.data();
          return Message(
            id: d.id,
            senderId: data['senderId'] as String? ?? '',
            text: data['text'] as String? ?? '',
            imageUrl: data['imageUrl'] as String?,
            sentAt: (data['sentAt'] as Timestamp?)?.toDate(),
          );
        }).toList(),
      );

  @override
  Stream<ChatMeta> chatMeta(String chatId) =>
      _chats.doc(chatId).snapshots().map((d) {
        final data = d.data() ?? const <String, dynamic>{};
        final typing = (data['typing'] as Map<String, dynamic>?) ?? const {};
        final lastRead =
            (data['lastRead'] as Map<String, dynamic>?) ?? const {};
        return ChatMeta(
          typing: {
            for (final e in typing.entries)
              if (e.value == true) e.key,
          },
          lastRead: {
            for (final e in lastRead.entries)
              if (e.value is Timestamp) e.key: (e.value as Timestamp).toDate(),
          },
        );
      });

  @override
  Future<void> sendMessage({
    required String chatId,
    required List<String> members,
    required String senderId,
    required String text,
  }) => _post(
    chatId: chatId,
    members: members,
    senderId: senderId,
    message: {'text': text},
    preview: text,
  );

  @override
  Future<void> sendImage({
    required String chatId,
    required List<String> members,
    required String senderId,
    required PickedImage image,
  }) async {
    final ref = _storage.ref(
      'chat_images/$chatId/${_uuid.v4()}.${image.extension}',
    );
    await ref.putData(
      image.bytes,
      SettableMetadata(
        contentType: image.mimeType,
        customMetadata: {'senderId': senderId},
      ),
    );
    final url = await ref.getDownloadURL();
    await _post(
      chatId: chatId,
      members: members,
      senderId: senderId,
      message: {'text': '', 'imageUrl': url},
      preview: '📷 Photo',
    );
  }

  Future<void> _post({
    required String chatId,
    required List<String> members,
    required String senderId,
    required Map<String, Object> message,
    required String preview,
  }) async {
    final chat = _chats.doc(chatId);
    final batch = _db.batch()
      ..set(chat.collection('messages').doc(), {
        ...message,
        'senderId': senderId,
        'sentAt': FieldValue.serverTimestamp(),
      })
      ..set(chat, {
        'members': members,
        'lastMessage': preview,
        'updatedAt': FieldValue.serverTimestamp(),
        'typing': {senderId: false},
      }, SetOptions(merge: true));
    await batch.commit();
  }

  @override
  Future<void> setTyping({
    required String chatId,
    required List<String> members,
    required String userId,
    required bool typing,
  }) => _chats.doc(chatId).set({
    'members': members,
    'typing': {userId: typing},
  }, SetOptions(merge: true));

  @override
  Future<void> markRead({
    required String chatId,
    required List<String> members,
    required String userId,
  }) => _chats.doc(chatId).set({
    'members': members,
    'lastRead': {userId: FieldValue.serverTimestamp()},
  }, SetOptions(merge: true));

  static ChatUser _toUser(String id, Map<String, dynamic> data) => ChatUser(
    id: id,
    name: data['name'] as String? ?? '',
    email: data['email'] as String? ?? '',
    online: data['online'] as bool? ?? false,
    lastSeen: (data['lastSeen'] as Timestamp?)?.toDate(),
  );
}
