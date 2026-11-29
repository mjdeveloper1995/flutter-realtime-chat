import 'package:flutter_realtime_chat/features/chat/presentation/bloc/chat_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_chat_repository.dart';

void main() {
  test('sends trimmed messages and ignores empty ones', () async {
    final repo = FakeChatRepository();
    final mine = ChatCubit(repo, currentUserId: 'me', otherUserId: 'a');
    final theirs = ChatCubit(repo, currentUserId: 'a', otherUserId: 'me');
    expect(mine.chatId, theirs.chatId);

    await mine.send('   ');
    await mine.send('  Hello Asha  ');
    await theirs.send('Hi Mayur!');
    await Future<void>.delayed(Duration.zero);

    expect(mine.state.loading, isFalse);
    expect(mine.state.messages.map((m) => m.text), ['Hello Asha', 'Hi Mayur!']);
    expect(theirs.state.messages.first.isMine('me'), isTrue);

    await mine.close();
    await theirs.close();
  });
}
