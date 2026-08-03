import 'dart:math';

abstract final class ContactMatcher {
  /// Maps relationship terms to standard contact display names or search targets
  static String mapRelationTerm(String input) {
    final clean = normalize(input);
    if (clean == 'annem' || clean == 'anne') return 'anne';
    if (clean == 'babam' || clean == 'baba') return 'baba';
    if (clean == 'kardesim' || clean == 'kardes') return 'kardes';
    return clean;
  }

  /// Normalizes Turkish characters and removes punctuation & case
  static String normalize(String text) {
    if (text.trim().isEmpty) return '';

    String result = text.toLowerCase().trim();
    result = result
        .replaceAll('ı', 'i')
        .replaceAll('ğ', 'g')
        .replaceAll('ü', 'u')
        .replaceAll('ş', 's')
        .replaceAll('ö', 'o')
        .replaceAll('ç', 'c');

    result = result.replaceAll(RegExp(r'[.,!?:;""' "'" r'\\/-]'), ' ');
    result = result.replaceAll(RegExp(r'\s+'), ' ').trim();
    return result;
  }

  /// Calculates a similarity score between query and target string (0.0 to 1.0)
  static double calculateSimilarity(String query, String target) {
    final normQuery = normalize(query);
    final normTarget = normalize(target);

    if (normQuery.isEmpty || normTarget.isEmpty) return 0.0;
    if (normQuery == normTarget) return 1.0;

    // Check relationship equality
    final relQuery = mapRelationTerm(query);
    final relTarget = mapRelationTerm(target);
    if (relQuery == relTarget) return 1.0;

    // Check tokens (e.g. "Ali" in "Ali Yılmaz")
    final queryTokens = normQuery.split(' ');
    final targetTokens = normTarget.split(' ');

    for (final qToken in queryTokens) {
      for (final tToken in targetTokens) {
        if (qToken == tToken) {
          // Exact token match (e.g., "Ali" matching "Ali")
          return 0.95;
        }
        if (tToken.startsWith(qToken) && qToken.length >= 2) {
          return 0.85;
        }
      }
    }

    if (normTarget.contains(normQuery) && normQuery.length >= 3) {
      return 0.85;
    }

    // Levenshtein similarity calculation
    final distance = _levenshteinDistance(normQuery, normTarget);
    final maxLength = max(normQuery.length, normTarget.length);

    if (maxLength == 0) return 1.0;
    final similarity = 1.0 - (distance / maxLength);
    return max(0.0, similarity);
  }

  static int _levenshteinDistance(String s1, String s2) {
    if (s1 == s2) return 0;
    if (s1.isEmpty) return s2.length;
    if (s2.isEmpty) return s1.length;

    List<int> v0 = List<int>.generate(s2.length + 1, (i) => i);
    List<int> v1 = List<int>.filled(s2.length + 1, 0);

    for (int i = 0; i < s1.length; i++) {
      v1[0] = i + 1;

      for (int j = 0; j < s2.length; j++) {
        int cost = (s1[i] == s2[j]) ? 0 : 1;
        v1[j + 1] = min(
          v1[j] + 1,
          min(
            v0[j + 1] + 1,
            v0[j] + cost,
          ),
        );
      }

      for (int j = 0; j <= s2.length; j++) {
        v0[j] = v1[j];
      }
    }

    return v1[s2.length];
  }
}
