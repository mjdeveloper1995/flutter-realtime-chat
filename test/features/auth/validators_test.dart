import 'package:flutter_realtime_chat/features/auth/presentation/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('email', () {
    expect(Validators.email(''), isNotNull);
    expect(Validators.email('nope'), isNotNull);
    expect(Validators.email('a@b.co'), isNull);
  });

  test('password', () {
    expect(Validators.password('12345'), isNotNull);
    expect(Validators.password('123456'), isNull);
  });

  test('name', () {
    expect(Validators.name('  '), isNotNull);
    expect(Validators.name('Mayur'), isNull);
  });
}
