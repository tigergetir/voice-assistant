import 'dart:math' as math;
import '../domain/commands/base_command.dart';

abstract final class CommandMatcher {
  /// Calculates Levenshtein similarity distance between 0.0 and 1.0.
  static double calculateSimilarity(String s1, String s2) {
    if (s1 == s2) return 1.0;
    if (s1.isEmpty || s2.isEmpty) return 0.0;

    final distance = _levenshteinDistance(s1, s2);
    final maxLen = math.max(s1.length, s2.length);
    return (1.0 - (distance / maxLen)).clamp(0.0, 1.0);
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
        v1[j + 1] = math.min(
          v1[j] + 1,
          math.min(v0[j + 1] + 1, v0[j] + cost),
        );
      }

      for (int j = 0; j <= s2.length; j++) {
        v0[j] = v1[j];
      }
    }

    return v1[s2.length];
  }

  /// Evaluates a command against normalized input, combining command logic and keyword/alias similarity.
  static double evaluateConfidence(BaseCommand command, String normalizedInput) {
    // 1. Direct logic score from command
    final logicScore = command.calculateMatchScore(normalizedInput);
    if (logicScore > 0.8) return logicScore;
    if (logicScore == 0.0) return 0.0; // Command explicitly rejected this input

    // 2. Alias matching
    for (final alias in command.entity.aliases) {
      final similarity = calculateSimilarity(alias, normalizedInput);
      if (similarity > 0.8) return similarity;
    }

    // 3. Keyword matching
    double bestKeywordScore = 0.0;
    for (final keyword in command.entity.keywords) {
      if (keyword.length <= 2) continue; // Skip tiny keywords
      if (normalizedInput == keyword ||
          normalizedInput.startsWith('$keyword ') ||
          normalizedInput.endsWith(' $keyword') ||
          normalizedInput.contains(' $keyword ')) {
        bestKeywordScore = math.max(bestKeywordScore, 0.85);
      } else {
        final similarity = calculateSimilarity(keyword, normalizedInput);
        bestKeywordScore = math.max(bestKeywordScore, similarity * 0.7);
      }
    }

    return math.max(logicScore, bestKeywordScore).clamp(0.0, 1.0);
  }
}
