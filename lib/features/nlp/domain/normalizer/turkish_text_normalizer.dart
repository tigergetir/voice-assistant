class TurkishTextNormalizer {
  static const Set<String> _stopWords = {
    'lütfen',
    'biraz',
    'istiyorum',
    'bana',
    'mı',
    'mi',
    'mu',
    'mü',
    'şu',
    'bu',
    'o',
    'gibi',
    'için',
    'veya',
    've',
    'ya',
    'da',
    'de',
  };

  String normalize(String text) {
    if (text.isEmpty) return '';

    // Turkish lowercasing
    String lowered = text
        .replaceAll('İ', 'i')
        .replaceAll('I', 'ı')
        .toLowerCase();

    // Strip apostrophes and suffixes before lowercasing cleaning (e.g. Ahmet'i -> ahmet, Spotify'ı -> spotify)
    lowered = lowered.replaceAll(RegExp(r"\x27[a-zçğıöşü]+"), "");

    // Punctuation removal except spaces
    final cleanPunct = lowered.replaceAll(RegExp(r'[^\w\sçğıöşüÇĞİÖŞÜ]'), ' ');

    // Split words, trim whitespace, filter stop-words
    final tokens = cleanPunct
        .split(RegExp(r'\s+'))
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty && !_stopWords.contains(t))
        .toList();

    return tokens.join(' ');
  }

  String replaceTurkishVariations(String text) {
    return text
        .replaceAll('ç', 'c')
        .replaceAll('ğ', 'g')
        .replaceAll('ı', 'i')
        .replaceAll('ö', 'o')
        .replaceAll('ş', 's')
        .replaceAll('ü', 'u');
  }
}
