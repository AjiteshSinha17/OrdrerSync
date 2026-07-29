/// Validation utility functions.
class Validators {
  Validators._();

  /// Regex pattern for validating email addresses.
  static final RegExp _emailRegex = RegExp(
    r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@'
    r'((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$',
  );

  /// Regex pattern for validating phone numbers (minimum 10 digits).
  static final RegExp _phoneRegex = RegExp(r'^\+?[0-9]{10,14}$');

  /// Validates an email address.
  static bool isValidEmail(String? email) {
    if (email == null || email.trim().isEmpty) return false;
    return _emailRegex.hasMatch(email);
  }

  /// Validates a phone number.
  static bool isValidPhone(String? phone) {
    if (phone == null || phone.trim().isEmpty) return false;
    // Strip spaces/hyphens for validation
    final cleanPhone = phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    return _phoneRegex.hasMatch(cleanPhone);
  }

  /// Validates that a string is not empty.
  static bool isNotEmpty(String? value) {
    return value != null && value.trim().isNotEmpty;
  }
}
