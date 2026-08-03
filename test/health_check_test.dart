import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/features/developer/data/models/engine_health_model.dart';
import 'package:jarvis/features/developer/domain/services/diagnostics/health_check_service.dart';
import 'package:jarvis/features/nlp/domain/services/nlp_engine.dart';
import 'package:jarvis/features/nlp/domain/services/nlp_engine_service.dart';
import 'package:jarvis/features/workflow/domain/services/workflow_engine.dart';
import 'package:jarvis/features/workflow/domain/services/workflow_engine_service.dart';

void main() {
  group('HealthCheckService Unit Tests', () {
    late ApplicationKernel kernel;
    late HealthCheckService healthCheckService;

    setUp(() {
      ApplicationKernel.resetForTesting();
      kernel = ApplicationKernel();
      healthCheckService = HealthCheckService(kernel);
    });

    test('1. HealthCheckService returns OK status for booted running engines', () async {
      final mockNlp = NLPEngine(NLPEngineService(kernel.eventBus));
      final mockWorkflow = WorkflowEngine(WorkflowEngineService(kernel.eventBus));

      kernel.registerEngine(mockNlp);
      kernel.registerEngine(mockWorkflow);
      await kernel.boot();

      final healthList = healthCheckService.checkAllEngines();
      expect(healthList.length, equals(2));
      expect(healthList[0].status, equals(EngineHealthStatus.ok));
      expect(healthList[1].status, equals(EngineHealthStatus.ok));
    });

    test('2. HealthCheckService evaluates unbooted engine as warning status', () {
      final mockNlp = NLPEngine(NLPEngineService(kernel.eventBus));
      kernel.registerEngine(mockNlp);

      final healthList = healthCheckService.checkAllEngines();
      expect(healthList.length, equals(1));
      expect(healthList.first.status, equals(EngineHealthStatus.warning));
    });
  });
}
