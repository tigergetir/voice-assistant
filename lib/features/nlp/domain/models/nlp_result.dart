import '../entities/nlp_intent_category.dart';

class NlpResult {
  final String rawText;
  final String normalizedText;
  final NlpIntentCategory category;
  final String intentAction;
  final double confidence;
  final Map<String, String> extractedEntities;
  final int durationMs;

  const NlpResult({
    required this.rawText,
    required this.normalizedText,
    required this.category,
    required this.intentAction,
    required this.confidence,
    this.extractedEntities = const {},
    required this.durationMs,
  });

  bool get isHighConfidence => confidence >= 0.70;

  factory NlpResult.unknown(String rawText, int durationMs) {
    return NlpResult(
      rawText: rawText,
      normalizedText: rawText.toLowerCase().trim(),
      category: NlpIntentCategory.unknown,
      intentAction: 'UNKNOWN_INTENT',
      confidence: 0.0,
      extractedEntities: const {},
      durationMs: durationMs,
    );
  }
}
