import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/core/lifecycle/engine_lifecycle_state.dart';
import 'package:jarvis/features/nlp/domain/services/nlp_engine.dart';
import 'package:jarvis/features/nlp/domain/services/nlp_engine_service.dart';

void main() {
  group('Sprint 29 - Rule-Based NLP Engine Full Integration Tests', () {
    late ApplicationKernel kernel;
    late NLPEngineService service;
    late NLPEngine engine;

    setUp(() {
      ApplicationKernel.resetForTesting();
      kernel = ApplicationKernel();
      service = NLPEngineService(kernel.eventBus);
      engine = NLPEngine(service);
    });

    tearDown(() async {
      await kernel.shutdown();
    });

    test('NLPEngine registers and boots cleanly in ApplicationKernel', () async {
      kernel.registerEngine(engine);
      await kernel.boot();

      expect(kernel.isInitialized, isTrue);
      expect(kernel.registry.registeredEngines.contains(engine), isTrue);
      expect(engine.state, equals(EngineLifecycleState.running));

      final result = service.processInput("Ahmet'i ara");
      expect(result.isHighConfidence, isTrue);
      expect(result.extractedEntities['person'], equals('Ahmet'));
    });
  });
}
