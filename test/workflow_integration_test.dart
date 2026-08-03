import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/core/lifecycle/engine_lifecycle_state.dart';
import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import 'package:jarvis/features/workflow/domain/executor/workflow_step_executor.dart';
import 'package:jarvis/features/workflow/domain/repository/workflow_repository.dart';
import 'package:jarvis/features/workflow/domain/services/workflow_engine.dart';
import 'package:jarvis/features/workflow/domain/services/workflow_engine_service.dart';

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
  group('Sprint 28 - Workflow Engine Full Integration Tests', () {
    late ApplicationKernel kernel;
    late MockPlatformLauncher mockLauncher;
    late WorkflowEngineService service;
    late WorkflowEngine engine;

    setUp(() {
      ApplicationKernel.resetForTesting();
      kernel = ApplicationKernel();
      mockLauncher = MockPlatformLauncher();
      final repository = WorkflowRepository();
      final executor = WorkflowStepExecutor(mockLauncher);
      service = WorkflowEngineService(kernel.eventBus, repository, executor, mockLauncher);
      engine = WorkflowEngine(service);
    });

    tearDown(() async {
      await kernel.shutdown();
    });

    test('WorkflowEngine registers and boots cleanly in ApplicationKernel', () async {
      kernel.registerEngine(engine);
      await kernel.boot();

      expect(kernel.isInitialized, isTrue);
      expect(kernel.registry.registeredEngines.contains(engine), isTrue);
      expect(engine.state, equals(EngineLifecycleState.running));

      final history = await service.processCommandText("İşe gidiyorum");
      expect(history, isNotNull);
      expect(history!.isSuccess, isTrue);
      expect(history.executedStepsCount, equals(4));
    });
  });
}
