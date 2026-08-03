import '../entities/nlp_intent_category.dart';
import '../models/nlp_result.dart';

class RuleIntentClassifier {
  NlpResult classify({
    required String rawText,
    required String normalizedText,
    required String canonicalText,
    required Map<String, String> entities,
    required int durationMs,
  }) {
    final lower = canonicalText.toLowerCase().trim();

    if (rawText.trim().isEmpty || lower.isEmpty) {
      return NlpResult.unknown(rawText, durationMs);
    }

    // 1. Workflow Routines (Highest Priority Exact Matches)
    if (lower.contains('ise gidiyorum') ||
        lower.contains('eve gidiyorum') ||
        lower.contains('toplanti modu') ||
        lower.contains('gece modu') ||
        lower.contains('rutin')) {
      return NlpResult(
        rawText: rawText,
        normalizedText: normalizedText,
        category: NlpIntentCategory.workflow,
        intentAction: 'EXECUTE_WORKFLOW',
        confidence: 0.95,
        extractedEntities: entities,
        durationMs: durationMs,
      );
    }

    // 2. Phone Call Intent
    if (lower.contains('call') || lower.contains('ara') || lower.contains('telefon') || entities.containsKey('phone')) {
      return NlpResult(
        rawText: rawText,
        normalizedText: normalizedText,
        category: NlpIntentCategory.phoneCall,
        intentAction: 'MAKE_CALL',
        confidence: 0.95,
        extractedEntities: entities,
        durationMs: durationMs,
      );
    }

    // 3. Media Control Intent
    if (lower.contains('play') ||
        lower.contains('pause') ||
        lower.contains('müzik') ||
        lower.contains('muzik') ||
        lower.contains('müziği') ||
        lower.contains('muzigi') ||
        lower.contains('şarkı') ||
        lower.contains('sarki') ||
        lower.contains('album') ||
        lower.contains('playlist') ||
        lower.contains('next') ||
        lower.contains('previous')) {
      return NlpResult(
        rawText: rawText,
        normalizedText: normalizedText,
        category: NlpIntentCategory.mediaControl,
        intentAction: lower.contains('pause') ? 'PAUSE' : 'PLAY',
        confidence: 0.92,
        extractedEntities: entities,
        durationMs: durationMs,
      );
    }

    // 4. Messaging Intent
    if (lower.contains('send') || lower.contains('mesaj') || lower.contains('paylas') || lower.contains('whatsapp') || lower.contains('telegram')) {
      return NlpResult(
        rawText: rawText,
        normalizedText: normalizedText,
        category: NlpIntentCategory.messaging,
        intentAction: 'SEND_MESSAGE',
        confidence: 0.90,
        extractedEntities: entities,
        durationMs: durationMs,
      );
    }

    // 5. Navigation Intent
    if (lower.contains('navigate') || lower.contains('harita') || lower.contains('navigasyon') || lower.contains('yol')) {
      return NlpResult(
        rawText: rawText,
        normalizedText: normalizedText,
        category: NlpIntentCategory.navigation,
        intentAction: 'OPEN_NAVIGATION',
        confidence: 0.90,
        extractedEntities: entities,
        durationMs: durationMs,
      );
    }

    // 6. App Launch Intent
    if (lower.contains('launch') || entities.containsKey('app')) {
      return NlpResult(
        rawText: rawText,
        normalizedText: normalizedText,
        category: NlpIntentCategory.appLaunch,
        intentAction: 'LAUNCH_APP',
        confidence: 0.92,
        extractedEntities: entities,
        durationMs: durationMs,
      );
    }

    // 7. Alarm Intent
    if (lower.contains('alarm') || (lower.contains('create') && entities.containsKey('time'))) {
      return NlpResult(
        rawText: rawText,
        normalizedText: normalizedText,
        category: NlpIntentCategory.alarm,
        intentAction: 'CREATE_ALARM',
        confidence: 0.88,
        extractedEntities: entities,
        durationMs: durationMs,
      );
    }

    // 8. Calendar Intent
    if (lower.contains('takvim') || lower.contains('etkinlik') || lower.contains('toplanti')) {
      return NlpResult(
        rawText: rawText,
        normalizedText: normalizedText,
        category: NlpIntentCategory.calendar,
        intentAction: 'CREATE_EVENT',
        confidence: 0.85,
        extractedEntities: entities,
        durationMs: durationMs,
      );
    }

    // 9. Device Control Intent
    if (lower.contains('fener') || lower.contains('bluetooth') || lower.contains('wifi') || lower.contains('ayarlar')) {
      return NlpResult(
        rawText: rawText,
        normalizedText: normalizedText,
        category: NlpIntentCategory.deviceControl,
        intentAction: 'DEVICE_CONTROL',
        confidence: 0.85,
        extractedEntities: entities,
        durationMs: durationMs,
      );
    }

    // Low confidence fallback for unclassified inputs
    return NlpResult(
      rawText: rawText,
      normalizedText: normalizedText,
      category: NlpIntentCategory.information,
      intentAction: 'GENERAL_QUERY',
      confidence: 0.55,
      extractedEntities: entities,
      durationMs: durationMs,
    );
  }
}
