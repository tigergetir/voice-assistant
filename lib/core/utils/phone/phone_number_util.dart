abstract final class PhoneNumberUtil {
  /// Validates if a raw string is a valid phone number format (at least 3 digits, optional +)
  static bool isValidPhoneNumber(String rawNumber) {
    final digitsOnly = rawNumber.replaceAll(RegExp(r'[^\d+]'), '');
    if (digitsOnly.length < 3) return false;
    final phoneRegex = RegExp(r'^\+?[0-9]{3,15}$');
    return phoneRegex.hasMatch(digitsOnly);
  }

  /// Sanitizes phone number string into standard digits and leading +
  static String sanitizePhoneNumber(String rawNumber) {
    return rawNumber.replaceAll(RegExp(r'[^\d+]'), '').trim();
  }
}
