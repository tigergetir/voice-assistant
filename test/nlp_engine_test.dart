import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/features/nlp/domain/entities/nlp_intent_category.dart';
import 'package:jarvis/features/nlp/domain/normalizer/turkish_text_normalizer.dart';
import 'package:jarvis/features/nlp/domain/services/nlp_engine_service.dart';

void main() {
  group('Sprint 29 - Rule-Based NLP Engine Unit Tests', () {
    late EventBus eventBus;
    late NLPEngineService service;
    late TurkishTextNormalizer normalizer;

    setUp(() {
      eventBus = EventBus();
      service = NLPEngineService(eventBus);
      normalizer = TurkishTextNormalizer();
    });

    test('1. TurkishTextNormalizer normalizes casing, punctuation, and stop words', () {
      try {
        final normalized = normalizer.normalize("Lütfen Spotify'ı açabilir misiniz?");
        expect(normalized, contains('spotify açabilir'));
        expect(normalized, isNot(contains('lütfen')));
      } catch (e) {
        print('TEST 1 FAILED: $e');
        rethrow;
      }
    });

    test('2. Synonym matching converts phrasing variants to same intent', () {
      try {
        final res1 = service.processInput("Müzik aç.");
        final res2 = service.processInput("Müzik çal.");
        final res3 = service.processInput("Biraz müzik dinlemek istiyorum.");

        expect(res1.category, equals(res2.category));
        expect(res2.category, equals(res3.category));
        expect(res1.category, equals(NlpIntentCategory.mediaControl));
      } catch (e) {
        print('TEST 2 FAILED: $e');
        rethrow;
      }
    });

    test('3. Phone call synonyms resolve to same PhoneCall intent', () {
      try {
        final res1 = service.processInput("Ahmet'i ara.");
        final res2 = service.processInput("Ahmet'e telefon et.");

        expect(res1.category, equals(NlpIntentCategory.phoneCall));
        expect(res2.category, equals(NlpIntentCategory.phoneCall));
        expect(res1.extractedEntities['person'], equals('Ahmet'));
        expect(res2.extractedEntities['person'], equals('Ahmet'));
      } catch (e) {
        print('TEST 3 FAILED: $e');
        rethrow;
      }
    });

    test('4. EntityExtractor extracts phone numbers and time', () {
      try {
        final res = service.processInput("05551234567 numarasını ara ve 07:00 alarm kur.");
        expect(res.extractedEntities['phone'], equals('5551234567'));
        expect(res.extractedEntities['time'], equals('07:00'));
      } catch (e) {
        print('TEST 4 FAILED: $e');
        rethrow;
      }
    });

    test('5. Low confidence fallback triggers for unknown inputs', () {
      try {
        final res = service.processInput("Uzay gemisini marsa fırlat");
        expect(res.isHighConfidence, isFalse);
        expect(res.confidence, lessThan(0.70));
        expect(eventBus.lastEvent?.eventType, equals(JarvisEventType.nlpLowConfidence));
      } catch (e) {
        print('TEST 5 FAILED: $e');
        rethrow;
      }
    });

    test('6. Empty input returns unknown intent result', () {
      try {
        final res = service.processInput("");
        expect(res.category, equals(NlpIntentCategory.unknown));
        expect(res.confidence, equals(0.0));
      } catch (e) {
        print('TEST 6 FAILED: $e');
        rethrow;
      }
    });
  });
}
