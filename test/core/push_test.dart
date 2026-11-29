import 'package:flutter_realtime_chat/core/push/push_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ChatPush.fromData reads chat and sender ids', () {
    expect(
      ChatPush.fromData({'chatId': 'a_b', 'senderId': 'a'}, title: 'Asha'),
      const ChatPush(chatId: 'a_b', senderId: 'a', title: 'Asha'),
    );
    expect(ChatPush.fromData({'chatId': 'a_b'}), isNull);
    expect(ChatPush.fromData(const {}), isNull);
  });
}
