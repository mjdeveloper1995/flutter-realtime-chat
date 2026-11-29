import 'package:flutter/material.dart';
import 'package:flutter_realtime_chat/app.dart';
import 'package:flutter_realtime_chat/core/di/injection.dart';
import 'package:flutter_realtime_chat/features/auth/domain/app_user.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_auth_repository.dart';

void main() {
  setUp(() async {
    await getIt.reset();
    await configureDependencies(
      authRepository: FakeAuthRepository(
        user: const AppUser(id: '1', email: 'mayur@example.com'),
      ),
    );
  });

  testWidgets('shows the home page and toggles theme', (tester) async {
    await tester.pumpWidget(const ChatApp());
    await tester.pumpAndSettle();

    expect(find.text('Hi, mayur 👋'), findsOneWidget);

    final before = Theme.of(tester.element(find.byType(Scaffold))).brightness;
    await tester.tap(find.byKey(const Key('themeToggle')));
    await tester.pumpAndSettle();
    final after = Theme.of(tester.element(find.byType(Scaffold))).brightness;

    expect(after, isNot(before));
  });
}
