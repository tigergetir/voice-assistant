import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/core/utils/logger/app_logger.dart';
import '../dictionary/synonym_dictionary.dart';
import '../matcher/entity_extractor.dart';
import '../models/nlp_result.dart';
import '../normalizer/turkish_text_normalizer.dart';
import '../parser/rule_intent_classifier.dart';

class NLPEngineService {
  final EventBus _eventBus;
  final TurkishTextNormalizer normalizer;
  final SynonymDictionary dictionary;
  final EntityExtractor entityExtractor;
  final RuleIntentClassifier classifier;

  NlpResult? _lastResult;

  NLPEngineService([
    EventBus? eventBus,
    TurkishTextNormalizer? norm,
    SynonymDictionary? dict,
    EntityExtractor? extractor,
    RuleIntentClassifier? classif,
  ])  : _eventBus = eventBus ?? EventBus(),
        normalizer = norm ?? TurkishTextNormalizer(),
        dictionary = dict ?? SynonymDictionary(),
        entityExtractor = extractor ?? EntityExtractor(),
        classifier = classif ?? RuleIntentClassifier();

  NlpResult? get lastResult => _lastResult;

  NlpResult processInput(String rawText) {
    final startTime = DateTime.now();
    AppLogger.info('NLPEngineService processing raw text: "$rawText"');

    final normalized = normalizer.normalize(rawText);
    final canonical = dictionary.applySynonyms(normalized);
    final entities = entityExtractor.extract(rawText, normalized);

    final durationMs = DateTime.now().difference(startTime).inMilliseconds;

    final result = classifier.classify(
      rawText: rawText,
      normalizedText: normalized,
      canonicalText: canonical,
      entities: entities,
      durationMs: durationMs,
    );

    _lastResult = result;

    if (result.isHighConfidence) {
      _eventBus.publish(JarvisEvent(
        eventType: JarvisEventType.nlpProcessed,
        sourceEngine: 'NLP_ENGINE',
        payload: {
          'category': result.category.code,
          'action': result.intentAction,
          'confidence': result.confidence,
          'normalized': result.normalizedText,
        },
      ));
    } else {
      _eventBus.publish(JarvisEvent(
        eventType: JarvisEventType.nlpLowConfidence,
        sourceEngine: 'NLP_ENGINE',
        payload: {
          'category': result.category.code,
          'confidence': result.confidence,
          'raw': rawText,
        },
      ));
    }

    return result;
  }
}
