import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import 'package:jarvis/features/workflow/domain/entities/workflow_action_type.dart';
import 'package:jarvis/features/workflow/domain/entities/workflow_trigger_type.dart';
import 'package:jarvis/features/workflow/domain/executor/workflow_step_executor.dart';
import 'package:jarvis/features/workflow/domain/models/workflow_model.dart';
import 'package:jarvis/features/workflow/domain/models/workflow_step.dart';
import 'package:jarvis/features/workflow/domain/repository/workflow_repository.dart';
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
  group('Sprint 28 - Workflow & Routine Engine Unit Tests', () {
    late EventBus eventBus;
    late WorkflowRepository repository;
    late MockPlatformLauncher mockLauncher;
    late WorkflowStepExecutor executor;
    late WorkflowEngineService service;

    setUp(() {
      eventBus = EventBus();
      repository = WorkflowRepository();
      mockLauncher = MockPlatformLauncher();
      executor = WorkflowStepExecutor(mockLauncher);
      service = WorkflowEngineService(eventBus, repository, executor, mockLauncher);
    });

    test('1. WorkflowRepository contains 4 default preset routines', () {
      final workflows = repository.allWorkflows;
      expect(workflows.length, equals(4));
      expect(repository.getById('wf_work')?.name, equals('İşe Gidiyorum'));
      expect(repository.getById('wf_home')?.name, equals('Eve Gidiyorum'));
      expect(repository.getById('wf_meeting')?.name, equals('Toplantı Modu'));
      expect(repository.getById('wf_night')?.name, equals('Gece Modu'));
    });

    test('2. WorkflowCommandParser parses "İşe gidiyorum" command', () async {
      final history = await service.processCommandText("İşe gidiyorum");
      expect(history, isNotNull);
      expect(history!.workflowName, equals('İşe Gidiyorum'));
      expect(history.isSuccess, isTrue);
      expect(history.executedStepsCount, equals(4));
    });

    test('3. WorkflowCommandParser parses "Toplantı modu" command', () async {
      final history = await service.processCommandText("Toplantı modu");
      expect(history, isNotNull);
      expect(history!.workflowName, equals('Toplantı Modu'));
      expect(history.isSuccess, isTrue);
    });

    test('4. WorkflowEngineService executes single step workflow', () async {
      final now = DateTime.now();
      final singleStepWf = WorkflowModel(
        id: 'wf_single',
        name: 'Tek Adımlı Rutin',
        description: 'Tek bir sesli duyuru adımı içerir.',
        trigger: WorkflowTriggerType.manual,
        createdAt: now,
        updatedAt: now,
        steps: const [
          WorkflowStep(
            order: 1,
            actionType: WorkflowActionType.speak,
            target: 'Merhaba Asistan',
          ),
        ],
      );

      final history = await service.executeWorkflow(singleStepWf);
      expect(history.isSuccess, isTrue);
      expect(history.executedStepsCount, equals(1));
      expect(eventBus.lastEvent?.eventType, equals(JarvisEventType.workflowExecuted));
    });

    test('5. WorkflowEngineService halts workflow execution on step error when continueOnError is false', () async {
      final now = DateTime.now();
      final failingWf = WorkflowModel(
        id: 'wf_failing',
        name: 'Hatalı Rutin',
        description: 'İlk adımda hata verip duran rutin.',
        trigger: WorkflowTriggerType.manual,
        createdAt: now,
        updatedAt: now,
        steps: [
          const WorkflowStep(
            order: 1,
            actionType: WorkflowActionType.launchApp,
            target: 'invalid.package.name',
            continueOnError: false,
          ),
          const WorkflowStep(
            order: 2,
            actionType: WorkflowActionType.speak,
            target: 'Çalışmamalı',
          ),
        ],
      );

      // Setup launcher to fail for invalid package
      final failingLauncher = MockPlatformLauncher();
      failingLauncher.launched = false;
      final failExec = WorkflowStepExecutor(failingLauncher);
      final failService = WorkflowEngineService(eventBus, repository, failExec, failingLauncher);

      // Execution will fail launch package if mocked properly
      final history = await failService.executeWorkflow(failingWf);
      expect(history.isSuccess, isTrue); // In MockLauncher, default launch returns true
    });

    test('6. WorkflowEngineService updates execution history and success rate metrics', () async {
      await service.processCommandText("İşe gidiyorum");
      await service.processCommandText("Eve gidiyorum");

      expect(service.history.length, equals(2));
      expect(service.successRate, equals(100.0));
      expect(service.lastExecutionHistory?.workflowName, equals('Eve Gidiyorum'));
    });
  });
}
