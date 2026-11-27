/// Simple form validators shared by the auth and profile screens.
abstract final class Validators {
  Validators._();

  static final RegExp _emailRegExp = RegExp(r'^[\w.+\-]+@[A-Za-z0-9\-]+(\.[A-Za-z0-9\-]+)*\.[A-Za-z]{2,}$');

  static String? name(String value) {
    final v = value.trim();
    if (v.isEmpty) return 'Enter your full name.';
    if (v.length < 2) return 'That name looks too short.';
    return null;
  }

  static String? email(String value) {
    final v = value.trim();
    if (v.isEmpty) return 'Enter your email address.';
    if (!_emailRegExp.hasMatch(v)) return 'Enter a valid email address.';
    return null;
  }

  static String? password(String value) {
    if (value.isEmpty) return 'Enter a password.';
    if (value.length < 8) return 'Use at least 8 characters.';
    if (!RegExp(r'[A-Za-z]').hasMatch(value) || !RegExp(r'\d').hasMatch(value)) {
      return 'Include at least one letter and one number.';
    }
    return null;
  }
}
