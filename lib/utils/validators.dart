/// Shared form and domain input validation helpers.
class Validators {
  Validators._();

  static final RegExp _tenDigitPhonePattern = RegExp(r'^\d{10}$');

  static bool isValidEmail(String value) {
    final trimmed = value.trim();
    return trimmed.contains('@') && trimmed.contains('.');
  }

  static bool isTenDigitPhone(String value) {
    return _tenDigitPhonePattern.hasMatch(value.trim());
  }

  static String normalizeIdentifier(String value) {
    final trimmed = value.trim();
    if (isTenDigitPhone(trimmed)) {
      return '$trimmed@phone.health';
    }
    return trimmed;
  }

  static String? validateEmailOrPhone(String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) {
      return 'Enter email or 10-digit number.';
    }
    if (isValidEmail(input) || isTenDigitPhone(input)) {
      return null;
    }
    return 'Enter a valid email or 10-digit number.';
  }

  static String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Enter your email.';
    }
    if (!email.contains('@')) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? validateRequiredPassword(String? value) {
    if ((value ?? '').isEmpty) {
      return 'Enter your password.';
    }
    return null;
  }

  static String? validateNewPassword(String? value) {
    final password = value ?? '';
    if (password.length < 6) {
      return 'Use at least 6 characters.';
    }
    return null;
  }

  static String? validatePasswordMatch(String? value, String expected) {
    if ((value ?? '') != expected) {
      return 'Passwords do not match.';
    }
    return null;
  }

  static String? validatePositiveNumber(
    String? value, {
    required String label,
    required bool allowDecimal,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Enter your $label.';
    }

    final parsed = allowDecimal ? double.tryParse(text) : int.tryParse(text);
    if (parsed == null) {
      return 'Enter a valid $label.';
    }

    if (parsed <= 0) {
      return '$label must be greater than 0.';
    }

    return null;
  }
}
