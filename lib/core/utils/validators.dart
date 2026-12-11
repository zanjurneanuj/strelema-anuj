class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
  static final RegExp _letter = RegExp(r'\p{L}', unicode: true);
  static final RegExp _nonDigit = RegExp(r'\D');

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter your name';
    if (text.length < 3) return 'Name must be at least 3 characters';
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter your email';
    if (!_emailRegex.hasMatch(text)) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Please enter your password';
    if (text.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != password) return 'Passwords do not match';
    return null;
  }

  static String? citizenName(String? value) {
    final letters = _letter.allMatches(value ?? '').length;
    if (letters < 3) return 'Name is required (min. 3 letters)';
    return null;
  }

  static String? mobile(String? value) {
    final digits = (value ?? '').replaceAll(_nonDigit, '');
    if (digits.isEmpty) return 'Mobile number is required';
    if (!'6789'.contains(digits[0])) {
      return 'Must be 10 digits and start with 6, 7, 8 or 9';
    }
    if (digits.length != 10) {
      return 'Enter a valid 10-digit mobile number (${digits.length} entered)';
    }
    return null;
  }
}
