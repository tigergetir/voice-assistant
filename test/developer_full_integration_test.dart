import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/events/jarvis_event.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/features/developer/domain/services/developer_engine.dart';
import 'package:jarvis/features/developer/domain/services/developer_engine_service.dart';

void main() {
  group('Sprint 30 - Developer Engine Full Integration Tests', () {
    late ApplicationKernel kernel;
    late DeveloperEngineService service;
    late DeveloperEngine developerEngine;

    setUp(() {
      ApplicationKernel.resetForTesting();
      kernel = ApplicationKernel();
      service = DeveloperEngineService(kernel.eventBus, kernel);
      developerEngine = DeveloperEngine(service);
    });

    tearDown(() async {
      await kernel.shutdown();
    });

    test('1. DeveloperEngine registers and boots cleanly in ApplicationKernel', () async {
      kernel.registerEngine(developerEngine);
      await kernel.boot();

      expect(developerEngine.id, equals('engine_developer'));
      expect(kernel.registry.registeredEngines.contains(developerEngine), isTrue);

      final healthList = service.runHealthChecks();
      expect(healthList.length, equals(1));
      expect(healthList.first.engineId, equals('engine_developer'));
    });

    test('2. Application Kernel events trigger EventLogger capture in integration flow', () async {
      kernel.registerEngine(developerEngine);
      await kernel.boot();

      kernel.eventBus.publish(JarvisEvent(
        eventType: JarvisEventType.intentDetected,
        sourceEngine: 'INTEGRATION_TEST',
        payload: {'intent': 'LAUNCH_APP'},
      ));

      await Future.delayed(const Duration(milliseconds: 50));

      final logs = service.logger.getLogs();
      expect(logs.isNotEmpty, isTrue);
      expect(logs.any((l) => l.module == 'INTEGRATION_TEST'), isTrue);
    });
  });
}
