import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/core/utils/logger/app_logger.dart';
import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../executor/workflow_step_executor.dart';
import '../models/workflow_execution_history.dart';
import '../models/workflow_model.dart';
import '../parser/workflow_command_parser.dart';
import '../repository/workflow_repository.dart';

class WorkflowEngineService {
  final EventBus _eventBus;
  final WorkflowRepository repository;
  final WorkflowStepExecutor executor;
  final WorkflowCommandParser parser;

  final List<WorkflowExecutionHistory> _history = [];
  String? _lastError;

  WorkflowEngineService([
    EventBus? eventBus,
    WorkflowRepository? repo,
    WorkflowStepExecutor? exec,
    PlatformIntentLauncher? launcher,
  ])  : _eventBus = eventBus ?? EventBus(),
        repository = repo ?? WorkflowRepository(),
        executor = exec ?? WorkflowStepExecutor(launcher),
        parser = WorkflowCommandParser(repo ?? WorkflowRepository());

  List<WorkflowExecutionHistory> get history => List.unmodifiable(_history);
  String? get lastError => _lastError;

  WorkflowExecutionHistory? get lastExecutionHistory =>
      _history.isNotEmpty ? _history.last : null;

  double get successRate {
    if (_history.isEmpty) return 100.0;
    final successCount = _history.where((h) => h.isSuccess).length;
    return (successCount / _history.length) * 100.0;
  }

  Future<WorkflowExecutionHistory> executeWorkflow(WorkflowModel workflow) async {
    AppLogger.info('Starting workflow execution: ${workflow.name} (${workflow.steps.length} steps)');

    final startTime = DateTime.now();
    final failedSteps = <String>[];
    int executedStepsCount = 0;
    bool isOverallSuccess = true;
    String? haltedReason;

    for (final step in workflow.steps) {
      final result = await executor.executeStep(step);
      executedStepsCount++;

      if (result.success) {
        _eventBus.publish(JarvisEvent(
          eventType: JarvisEventType.stepExecuted,
          sourceEngine: 'WORKFLOW_ENGINE',
          payload: {'step': result.stepName, 'workflow': workflow.name},
        ));
      } else {
        failedSteps.add(result.stepName);
        _lastError = result.error;

        _eventBus.publish(JarvisEvent(
          eventType: JarvisEventType.stepFailed,
          sourceEngine: 'WORKFLOW_ENGINE',
          payload: {'step': result.stepName, 'error': result.error},
        ));

        if (!step.continueOnError) {
          isOverallSuccess = false;
          haltedReason = 'Workflow ${step.order}. adımda durduruldu: ${result.error}';
          AppLogger.warning(haltedReason);
          break;
        }
      }
    }

    final endTime = DateTime.now();
    final durationMs = endTime.difference(startTime).inMilliseconds;

    final historyItem = WorkflowExecutionHistory(
      id: 'exec_${startTime.millisecondsSinceEpoch}',
      workflowId: workflow.id,
      workflowName: workflow.name,
      startTime: startTime,
      endTime: endTime,
      isSuccess: isOverallSuccess && failedSteps.isEmpty,
      executedStepsCount: executedStepsCount,
      failedSteps: failedSteps,
      durationMs: durationMs,
      errorMessage: haltedReason ?? (failedSteps.isNotEmpty ? failedSteps.join(', ') : null),
    );

    _history.add(historyItem);

    // Update workflow last execution timestamp & count
    final updatedWf = workflow.copyWith(
      lastExecution: endTime,
      executionCount: workflow.executionCount + 1,
    );
    repository.updateWorkflow(updatedWf);

    if (historyItem.isSuccess) {
      _eventBus.publish(JarvisEvent(
        eventType: JarvisEventType.workflowExecuted,
        sourceEngine: 'WORKFLOW_ENGINE',
        payload: {
          'workflowId': workflow.id,
          'workflowName': workflow.name,
          'durationMs': durationMs,
        },
      ));
    } else if (haltedReason != null) {
      _eventBus.publish(JarvisEvent(
        eventType: JarvisEventType.workflowHalted,
        sourceEngine: 'WORKFLOW_ENGINE',
        payload: {
          'workflowId': workflow.id,
          'reason': haltedReason,
        },
      ));
    } else {
      _eventBus.publish(JarvisEvent(
        eventType: JarvisEventType.workflowFailed,
        sourceEngine: 'WORKFLOW_ENGINE',
        payload: {
          'workflowId': workflow.id,
          'failedSteps': failedSteps,
        },
      ));
    }

    return historyItem;
  }

  Future<WorkflowExecutionHistory?> processCommandText(String commandText) async {
    final workflow = parser.parse(commandText);
    if (workflow == null) {
      _lastError = 'Komut ile eşleşen workflow bulunamadı: $commandText';
      AppLogger.warning(_lastError!);
      return null;
    }

    if (!workflow.enabled) {
      _lastError = 'Workflow devre dışı bırakılmış: ${workflow.name}';
      AppLogger.warning(_lastError!);
      return null;
    }

    return await executeWorkflow(workflow);
  }
}
