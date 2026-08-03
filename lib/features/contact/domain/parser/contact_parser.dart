abstract final class ContactParser {
  /// Extracts contact name from raw command string (e.g., "Ali'yi ara" -> "Ali")
  static String extractContactName(String rawCommand) {
    if (rawCommand.trim().isEmpty) return '';

    // Standardize apostrophes
    String text = rawCommand.replaceAll('’', "'").trim();

    // Remove action verbs at the end or beginning
    final actionPatterns = [
      RegExp(r'\s+ara(sana|sin|yin)?$', caseSensitive: false),
      RegExp(r'\s+telefon\s+et$', caseSensitive: false),
      RegExp(r'\s+arama\s+yap$', caseSensitive: false),
      RegExp(r'\s+bul$', caseSensitive: false),
      RegExp(r'^ara\s+', caseSensitive: false),
    ];

    for (final pattern in actionPatterns) {
      text = text.replaceAll(pattern, '').trim();
    }

    if (text.isEmpty) return '';

    // Check specific possessive/accusative relational forms
    final lowerText = text.toLowerCase();
    if (lowerText == 'annemi' || lowerText == 'anneyi' || lowerText == 'annem') {
      return 'Anne';
    }
    if (lowerText == 'babamı' || lowerText == 'babayi' || lowerText == 'babam') {
      return 'Baba';
    }
    if (lowerText == 'kardeşimi' || lowerText == 'kardesimi' || lowerText == 'kardeşim') {
      return 'Kardeş';
    }
    if (lowerText == 'patronu' || lowerText == 'patronum') {
      return 'Patron';
    }

    // Handle Turkish apostrophe suffixes (e.g. Ali'yi -> Ali, Mehmet'i -> Mehmet, Ayşe'yi -> Ayşe)
    if (text.contains("'")) {
      final parts = text.split("'");
      if (parts.isNotEmpty && parts[0].trim().isNotEmpty) {
        return parts[0].trim();
      }
    }

    // Handle non-apostrophe accusative suffixes (e.g., Aliyi -> Ali, Mehmeti -> Mehmet)
    // Suffixes: -yi, -yi, -yu, -yü, -i, -ı, -u, -ü
    text = _trimSuffixes(text);

    return text.trim();
  }

  static String _trimSuffixes(String input) {
    final lower = input.toLowerCase();

    // Check relationship base words first
    if (lower == 'annemi') return 'Anne';
    if (lower == 'babamı') return 'Baba';
    if (lower == 'kardeşimi') return 'Kardeş';

    // Common ending accusatives for names
    final suffixRegexp = RegExp(
      r'(yi|yı|yu|yü|i|ı|u|ü|e|a)$',
      caseSensitive: false,
    );

    if (input.length > 3 && suffixRegexp.hasMatch(input)) {
      final candidate = input.replaceFirst(suffixRegexp, '');
      // Only trim if candidate is at least 3 chars long
      if (candidate.length >= 3) {
        return candidate;
      }
    }

    return input;
  }
}
