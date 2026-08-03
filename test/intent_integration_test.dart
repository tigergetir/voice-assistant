import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/features/app_integration/domain/registry/app_registry.dart';
import 'package:jarvis/features/intent_engine/domain/registry/deep_link_registry.dart';
import 'package:jarvis/features/intent_engine/domain/router/intent_router.dart';
import 'package:jarvis/features/intent_engine/domain/services/intent_engine.dart';
import 'package:jarvis/features/intent_engine/domain/services/intent_engine_service.dart';

import 'package:jarvis/core/lifecycle/engine_lifecycle_state.dart';

void main() {
  group('Sprint 24 - Intent Intelligence Engine Integration Tests', () {
    late ApplicationKernel kernel;

    setUp(() {
      ApplicationKernel.resetForTesting();
      kernel = ApplicationKernel();
    });

    tearDown(() async {
      await kernel.shutdown();
    });

    test('IntentEngine boots and registers cleanly in ApplicationKernel', () async {
      final appRegistry = AppRegistry();
      final deepLinkRegistry = DeepLinkRegistry();
      final router = IntentRouter(deepLinkRegistry);
      final service = IntentEngineService(appRegistry, deepLinkRegistry, router, kernel.eventBus);
      final intentEngine = IntentEngine(service);

      kernel.registerEngine(intentEngine);
      await kernel.boot();

      expect(kernel.isInitialized, isTrue);
      expect(kernel.registry.registeredEngines.contains(intentEngine), isTrue);
      expect(intentEngine.state, equals(EngineLifecycleState.running));
    });
  });
}
