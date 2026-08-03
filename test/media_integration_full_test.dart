import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/core/lifecycle/engine_lifecycle_state.dart';
import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import 'package:jarvis/features/integrations/media/domain/platform/media_session_platform_service.dart';
import 'package:jarvis/features/integrations/media/domain/registry/media_app_registry.dart';
import 'package:jarvis/features/integrations/media/domain/services/media_engine_service.dart';
import 'package:jarvis/features/integrations/media/domain/services/media_integration_engine.dart';

class MockPlatformLauncher extends PlatformIntentLauncher {
  bool launched = false;

  MockPlatformLauncher();

  @override
  Future<bool> launchUri(String uriString, {String? fallbackUrl}) async {
    launched = true;
    return true;
  }

  @override
  Future<bool> launchAppPackage(String packageName, {String? storeUrl}) async {
    launched = true;
    return true;
  }
}

void main() {
  group('Sprint 27 - Media Integration Pack Full Integration Tests', () {
    late ApplicationKernel kernel;
    late MockPlatformLauncher mockLauncher;
    late MediaEngineService service;
    late MediaIntegrationEngine engine;

    setUp(() {
      ApplicationKernel.resetForTesting();
      kernel = ApplicationKernel();
      mockLauncher = MockPlatformLauncher();
      final registry = MediaAppRegistry();
      final platformService = MediaSessionPlatformService();
      service = MediaEngineService(kernel.eventBus, registry, platformService, mockLauncher);
      engine = MediaIntegrationEngine(service);
    });

    tearDown(() async {
      await kernel.shutdown();
    });

    test('MediaIntegrationEngine registers and boots cleanly in ApplicationKernel', () async {
      kernel.registerEngine(engine);
      await kernel.boot();

      expect(kernel.isInitialized, isTrue);
      expect(kernel.registry.registeredEngines.contains(engine), isTrue);
      expect(engine.state, equals(EngineLifecycleState.running));

      final result = await service.processCommandText("Müziği oynat");
      expect(result.success, isTrue);
      expect(result.actionName, equals('PlayHandler'));
    });
  });
}
