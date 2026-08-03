abstract final class CommandParser {
  /// Normalizes input text for case-insensitive, punctuation-free, Turkish-character mapped processing.
  static String normalize(String rawInput) {
    if (rawInput.trim().isEmpty) return '';

    String text = rawInput.toLowerCase();

    // Map Turkish specific characters
    text = text
        .replaceAll('ı', 'i')
        .replaceAll('ğ', 'g')
        .replaceAll('ü', 'u')
        .replaceAll('ş', 's')
        .replaceAll('ö', 'o')
        .replaceAll('ç', 'c');

    // Remove punctuation marks
    text = text.replaceAll(RegExp(r'[.,!?:;""' "'" r'\\/-]'), ' ');

    // Normalize multiple spaces into single space and trim
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();

    return text;
  }
}
