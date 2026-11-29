import 'package:flutter_realtime_chat/features/auth/data/firebase_auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps Firebase error codes to friendly messages', () {
    expect(
      FirebaseAuthRepository.messageFor('invalid-credential'),
      'Email or password is incorrect.',
    );
    expect(
      FirebaseAuthRepository.messageFor('email-already-in-use'),
      'An account already exists for this email.',
    );
    expect(
      FirebaseAuthRepository.messageFor('something-new'),
      'Something went wrong. Please try again.',
    );
  });
}
