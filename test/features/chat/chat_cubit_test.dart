import 'package:fake_async/fake_async.dart';
import 'package:flutter_realtime_chat/features/chat/domain/chat_user.dart';
import 'package:flutter_realtime_chat/features/chat/presentation/bloc/chat_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_chat_repository.dart';
import '../../helpers/fake_image_picker.dart';

const asha = ChatUser(id: 'a', name: 'Asha', email: 'asha@example.com');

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

  test('shows the other person typing, then clears after a pause', () {
    fakeAsync((async) {
      final repo = FakeChatRepository();
      final mine = ChatCubit(repo, currentUserId: 'me', otherUserId: 'a');
      final theirs = ChatCubit(repo, currentUserId: 'a', otherUserId: 'me');
      async.flushMicrotasks();

      theirs
        ..onTextChanged('H')
        ..onTextChanged('He')
        ..onTextChanged('Hey');
      async.flushMicrotasks();
      expect(mine.state.otherTyping, isTrue);
      expect(repo.typingCalls, [true], reason: 'typing is sent only once');

      async.elapse(const Duration(seconds: 3));
      expect(mine.state.otherTyping, isFalse);

      mine.close();
      theirs.close();
      async.flushMicrotasks();
    });
  });

  test(
    'marks my messages as read once the other person opens the chat',
    () async {
      final repo = FakeChatRepository(users: const [asha]);
      final mine = ChatCubit(repo, currentUserId: 'me', otherUserId: 'a');
      await mine.send('Hello');
      await Future<void>.delayed(Duration.zero);
      expect(mine.state.isRead(mine.state.messages.single), isFalse);

      final theirs = ChatCubit(repo, currentUserId: 'a', otherUserId: 'me');
      await Future<void>.delayed(Duration.zero);
      expect(mine.state.isRead(mine.state.messages.single), isTrue);
      expect(mine.state.other, asha);

      await mine.close();
      await theirs.close();
    },
  );

  test('loads live presence of the other person', () async {
    final repo = FakeChatRepository(users: const [asha]);
    final mine = ChatCubit(repo, currentUserId: 'me', otherUserId: 'a');
    await Future<void>.delayed(Duration.zero);
    expect(mine.state.other?.online, isFalse);

    await repo.setPresence('a', online: true);
    await Future<void>.delayed(Duration.zero);
    expect(mine.state.other?.online, isTrue);

    await mine.close();
  });

  test('sends a photo and shows upload progress', () async {
    final repo = FakeChatRepository();
    final cubit = ChatCubit(repo, currentUserId: 'me', otherUserId: 'a');
    final states = <bool>[];
    final sub = cubit.stream.listen((s) => states.add(s.uploading));

    await cubit.sendImage(FakeImagePicker.sample);
    await Future<void>.delayed(Duration.zero);

    expect(states.first, isTrue);
    expect(cubit.state.uploading, isFalse);
    final msg = cubit.state.messages.single;
    expect(msg.isImage, isTrue);
    expect(msg.imageUrl, endsWith('.png'));

    await sub.cancel();
    await cubit.close();
  });

  test('reports a failed photo upload', () async {
    final repo = FakeChatRepository()..failNextUpload = true;
    final cubit = ChatCubit(repo, currentUserId: 'me', otherUserId: 'a');

    await cubit.sendImage(FakeImagePicker.sample);

    expect(cubit.state.uploading, isFalse);
    expect(cubit.state.error, contains("Couldn't send the photo"));
    await cubit.close();
  });
}
