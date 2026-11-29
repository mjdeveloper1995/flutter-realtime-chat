import 'package:flutter_realtime_chat/features/chat/domain/chat_repository.dart';
import 'package:flutter_realtime_chat/features/chat/domain/chat_user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('chatIdFor is the same from both sides', () {
    expect(
      ChatRepository.chatIdFor('bob', 'alice'),
      ChatRepository.chatIdFor('alice', 'bob'),
    );
    expect(ChatRepository.chatIdFor('bob', 'alice'), 'alice_bob');
  });

  test('ChatUser initials', () {
    expect(
      const ChatUser(id: '1', name: 'Mayur Jain', email: '').initials,
      'MJ',
    );
    expect(const ChatUser(id: '1', name: 'asha', email: '').initials, 'A');
  });
}
