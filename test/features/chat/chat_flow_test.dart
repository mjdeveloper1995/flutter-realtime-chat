import 'package:flutter/material.dart';
import 'package:flutter_realtime_chat/app.dart';
import 'package:flutter_realtime_chat/core/di/injection.dart';
import 'package:flutter_realtime_chat/core/media/image_picker_service.dart';
import 'package:flutter_realtime_chat/features/auth/domain/app_user.dart';
import 'package:flutter_realtime_chat/features/chat/domain/chat_user.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_chat_repository.dart';
import '../../helpers/fake_image_picker.dart';

void main() {
  late FakeChatRepository chats;
  late FakeImagePicker picker;

  setUp(() async {
    await getIt.reset();
    chats = FakeChatRepository(
      users: const [
        ChatUser(id: 'a', name: 'Asha Patel', email: 'asha@example.com'),
        ChatUser(id: 'r', name: 'Ravi', email: 'ravi@example.com'),
      ],
    );
    picker = FakeImagePicker(result: FakeImagePicker.sample);
    await configureDependencies(
      imagePicker: picker,
      authRepository: FakeAuthRepository(
        user: const AppUser(
          id: 'me',
          email: 'mayur@example.com',
          displayName: 'Mayur',
        ),
      ),
      chatRepository: chats,
    );
  });

  testWidgets('saves my profile and lists other users', (tester) async {
    await tester.pumpWidget(const ChatApp());
    await tester.pumpAndSettle();

    expect(find.text('Hi, Mayur 👋'), findsOneWidget);
    expect(find.text('Asha Patel'), findsOneWidget);
    expect(find.text('Ravi'), findsOneWidget);
    expect(find.text('Mayur'), findsNothing);

    await tester.enterText(find.byKey(const Key('userSearch')), 'rav');
    await tester.pumpAndSettle();
    expect(find.text('Asha Patel'), findsNothing);
    expect(find.text('Ravi'), findsOneWidget);
  });

  testWidgets('opens a chat and sends a message', (tester) async {
    await tester.pumpWidget(const ChatApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Asha Patel'));
    await tester.pumpAndSettle();
    expect(find.text('Say hi to Asha Patel 👋'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('messageInput')), 'Hello!');
    await tester.tap(find.byKey(const Key('sendButton')));
    await tester.pumpAndSettle();

    expect(find.text('Hello!'), findsOneWidget);
    final input = tester.widget<TextField>(
      find.byKey(const Key('messageInput')),
    );
    expect(input.controller!.text, isEmpty);
  });

  testWidgets('marks me online and shows online people', (tester) async {
    await chats.setPresence('a', online: true);
    await tester.pumpWidget(const ChatApp());
    await tester.pumpAndSettle();

    expect(chats.userById('me')?.online, isTrue);
    expect(find.byKey(const Key('onlineDot')), findsOneWidget);
    expect(find.text('Online'), findsOneWidget);
  });

  testWidgets('sign-out marks me offline', (tester) async {
    await tester.pumpWidget(const ChatApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('signOut')));
    await tester.pumpAndSettle();

    expect(chats.userById('me')?.online, isFalse);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('shows typing and read ticks in the chat', (tester) async {
    await tester.pumpWidget(const ChatApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Asha Patel'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('messageInput')), 'Hello!');
    await tester.tap(find.byKey(const Key('sendButton')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sentTick')), findsOneWidget);

    await chats.setTyping(
      chatId: 'a_me',
      members: const ['me', 'a'],
      userId: 'a',
      typing: true,
    );
    await tester.pumpAndSettle();
    expect(find.text('typing…'), findsOneWidget);

    await chats.markRead(
      chatId: 'a_me',
      members: const ['me', 'a'],
      userId: 'a',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('readTick')), findsOneWidget);
  });

  testWidgets('sends a photo from the gallery', (tester) async {
    await tester.pumpWidget(const ChatApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Asha Patel'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('attachButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pickGallery')));
    await tester.pumpAndSettle();

    expect(picker.requests, [ImageSourceType.gallery]);
    expect(find.byKey(const Key('photoMessage')), findsOneWidget);
  });

  testWidgets('cancelling the picker sends nothing', (tester) async {
    picker.result = null;
    await tester.pumpWidget(const ChatApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Asha Patel'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('attachButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pickCamera')));
    await tester.pumpAndSettle();

    expect(picker.requests, [ImageSourceType.camera]);
    expect(find.byKey(const Key('photoMessage')), findsNothing);
    expect(find.text('Say hi to Asha Patel 👋'), findsOneWidget);
  });

  testWidgets('shows an error when a photo fails to send', (tester) async {
    chats.failNextUpload = true;
    await tester.pumpWidget(const ChatApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Asha Patel'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('attachButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pickGallery')));
    await tester.pumpAndSettle();

    expect(
      find.text("Couldn't send the photo. Please try again."),
      findsOneWidget,
    );
  });

  testWidgets('theme toggle switches brightness', (tester) async {
    await tester.pumpWidget(const ChatApp());
    await tester.pumpAndSettle();

    final before = Theme.of(tester.element(find.byType(Scaffold))).brightness;
    await tester.tap(find.byKey(const Key('themeToggle')));
    await tester.pumpAndSettle();
    final after = Theme.of(tester.element(find.byType(Scaffold))).brightness;
    expect(after, isNot(before));
  });
}
