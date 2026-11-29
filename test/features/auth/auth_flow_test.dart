import 'package:flutter/material.dart';
import 'package:flutter_realtime_chat/app.dart';
import 'package:flutter_realtime_chat/core/di/injection.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_chat_repository.dart';
import '../../helpers/fake_push_service.dart';

void main() {
  late FakePushService push;

  setUp(() async {
    await getIt.reset();
    push = FakePushService();
    await configureDependencies(
      pushService: push,
      authRepository: FakeAuthRepository(),
      chatRepository: FakeChatRepository(),
    );
  });

  testWidgets('signed-out user sees sign-in, can sign in and sign out', (
    tester,
  ) async {
    await tester.pumpWidget(const ChatApp());
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('signIn_email')),
      'mayur@example.com',
    );
    await tester.enterText(find.byKey(const Key('signIn_password')), 'secret1');
    await tester.tap(find.byKey(const Key('signIn_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Hi, Mayur 👋'), findsOneWidget);

    await tester.tap(find.byKey(const Key('signOut')));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('shows validation errors and server errors', (tester) async {
    await tester.pumpWidget(const ChatApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('signIn_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('signIn_email')),
      'mayur@example.com',
    );
    await tester.enterText(find.byKey(const Key('signIn_password')), 'wrong1');
    await tester.tap(find.byKey(const Key('signIn_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Email or password is incorrect.'), findsOneWidget);
  });

  testWidgets('can create an account', (tester) async {
    await tester.pumpWidget(const ChatApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('New here? Create an account'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('signUp_name')), 'Asha');
    await tester.enterText(
      find.byKey(const Key('signUp_email')),
      'asha@example.com',
    );
    await tester.enterText(find.byKey(const Key('signUp_password')), 'secret2');
    await tester.tap(find.byKey(const Key('signUp_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Hi, Asha 👋'), findsOneWidget);
  });
}
