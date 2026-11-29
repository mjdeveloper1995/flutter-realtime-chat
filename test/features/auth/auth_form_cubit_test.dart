import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_realtime_chat/features/auth/presentation/bloc/auth_form_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_auth_repository.dart';

void main() {
  group('AuthFormCubit', () {
    blocTest<AuthFormCubit, AuthFormState>(
      'signs in with valid credentials',
      build: () => AuthFormCubit(FakeAuthRepository()),
      act: (c) => c.signIn('mayur@example.com', 'secret1'),
      expect: () => const [
        AuthFormState(status: AuthFormStatus.loading),
        AuthFormState(),
      ],
    );

    blocTest<AuthFormCubit, AuthFormState>(
      'shows an error for a wrong password',
      build: () => AuthFormCubit(FakeAuthRepository()),
      act: (c) => c.signIn('mayur@example.com', 'nope123'),
      expect: () => const [
        AuthFormState(status: AuthFormStatus.loading),
        AuthFormState(
          status: AuthFormStatus.failure,
          error: 'Email or password is incorrect.',
        ),
      ],
    );

    blocTest<AuthFormCubit, AuthFormState>(
      'shows an error when the email is taken on sign-up',
      build: () => AuthFormCubit(FakeAuthRepository()),
      act: (c) => c.signUp('Mayur', 'mayur@example.com', 'secret1'),
      expect: () => const [
        AuthFormState(status: AuthFormStatus.loading),
        AuthFormState(
          status: AuthFormStatus.failure,
          error: 'An account already exists for this email.',
        ),
      ],
    );
  });
}
