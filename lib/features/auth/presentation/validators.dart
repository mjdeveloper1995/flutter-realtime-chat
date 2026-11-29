abstract final class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your email.';
    if (!_email.hasMatch(v)) return 'Please enter a valid email.';
    return null;
  }

  static String? password(String? value) {
    if ((value ?? '').length < 6) return 'At least 6 characters.';
    return null;
  }

  static String? name(String? value) {
    if ((value?.trim() ?? '').isEmpty) return 'Please enter your name.';
    return null;
  }
}
