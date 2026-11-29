import 'package:flutter/material.dart';
import 'package:flutter_realtime_chat/app.dart';
import 'package:flutter_realtime_chat/core/di/injection.dart';
import 'package:flutter_realtime_chat/features/auth/domain/app_user.dart';
import 'package:flutter_realtime_chat/features/chat/domain/chat_user.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_chat_repository.dart';

void main() {
  late FakeChatRepository chats;

  setUp(() async {
    await getIt.reset();
    chats = FakeChatRepository(
      users: const [
        ChatUser(id: 'a', name: 'Asha Patel', email: 'asha@example.com'),
        ChatUser(id: 'r', name: 'Ravi', email: 'ravi@example.com'),
      ],
    );
    await configureDependencies(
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
