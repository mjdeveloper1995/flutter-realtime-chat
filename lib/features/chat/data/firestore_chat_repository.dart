import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/chat_repository.dart';
import '../domain/chat_user.dart';
import '../domain/message.dart';

/// Firestore layout:
/// - `users/{uid}`: { name, nameLower, email }
/// - `chats/{chatId}`: { members, lastMessage, updatedAt }
/// - `chats/{chatId}/messages/{id}`: { senderId, text, sentAt }
class FirestoreChatRepository implements ChatRepository {
  FirestoreChatRepository(this._db);

  final FirebaseFirestore _db;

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
  Stream<List<ChatUser>> users({required String currentUserId}) => _users
      .orderBy('nameLower')
      .snapshots()
      .map(
        (snap) => snap.docs
            .where((d) => d.id != currentUserId)
            .map(
              (d) => ChatUser(
                id: d.id,
                name: d.data()['name'] as String? ?? '',
                email: d.data()['email'] as String? ?? '',
              ),
            )
            .toList(),
      );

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
            sentAt: (data['sentAt'] as Timestamp?)?.toDate(),
          );
        }).toList(),
      );

  @override
  Future<void> sendMessage({
    required String chatId,
    required List<String> members,
    required String senderId,
    required String text,
  }) async {
    final chat = _chats.doc(chatId);
    final batch = _db.batch()
      ..set(chat.collection('messages').doc(), {
        'senderId': senderId,
        'text': text,
        'sentAt': FieldValue.serverTimestamp(),
      })
      ..set(chat, {
        'members': members,
        'lastMessage': text,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    await batch.commit();
  }
}
