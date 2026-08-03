import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import '../../domain/models/workflow_execution_history.dart';
import '../../domain/models/workflow_model.dart';
import '../../domain/services/workflow_engine.dart';
import '../../domain/services/workflow_engine_service.dart';

class WorkflowState {
  final int totalWorkflows;
  final String lastExecutedWorkflow;
  final int lastDurationMs;
  final double successRate;
  final String lastError;

  const WorkflowState({
    required this.totalWorkflows,
    this.lastExecutedWorkflow = 'Henüz çalıştırılmadı',
    this.lastDurationMs = 0,
    this.successRate = 100.0,
    this.lastError = 'Yok',
  });

  WorkflowState copyWith({
    int? totalWorkflows,
    String? lastExecutedWorkflow,
    int? lastDurationMs,
    double? successRate,
    String? lastError,
  }) {
    return WorkflowState(
      totalWorkflows: totalWorkflows ?? this.totalWorkflows,
      lastExecutedWorkflow: lastExecutedWorkflow ?? this.lastExecutedWorkflow,
      lastDurationMs: lastDurationMs ?? this.lastDurationMs,
      successRate: successRate ?? this.successRate,
      lastError: lastError ?? this.lastError,
    );
  }
}

class WorkflowController extends StateNotifier<WorkflowState> {
  final WorkflowEngineService _service;

  WorkflowController(this._service)
      : super(WorkflowState(
          totalWorkflows: _service.repository.allWorkflows.length,
          lastExecutedWorkflow: _service.lastExecutionHistory?.workflowName ?? 'Henüz çalıştırılmadı',
          lastDurationMs: _service.lastExecutionHistory?.durationMs ?? 0,
          successRate: _service.successRate,
          lastError: _service.lastError ?? 'Yok',
        ));

  void _updateState() {
    state = state.copyWith(
      totalWorkflows: _service.repository.allWorkflows.length,
      lastExecutedWorkflow: _service.lastExecutionHistory?.workflowName ?? 'Henüz çalıştırılmadı',
      lastDurationMs: _service.lastExecutionHistory?.durationMs ?? 0,
      successRate: _service.successRate,
      lastError: _service.lastError ?? 'Yok',
    );
  }

  Future<WorkflowExecutionHistory?> processCommand(String text) async {
    final history = await _service.processCommandText(text);
    _updateState();
    return history;
  }

  Future<WorkflowExecutionHistory> executeWorkflow(WorkflowModel workflow) async {
    final history = await _service.executeWorkflow(workflow);
    _updateState();
    return history;
  }

  void refreshState() {
    _updateState();
  }
}

final workflowEngineServiceProvider = Provider<WorkflowEngineService>((ref) {
  final eventBus = EventBus();
  return WorkflowEngineService(eventBus);
});

final workflowEngineProvider = Provider<WorkflowEngine>((ref) {
  final service = ref.watch(workflowEngineServiceProvider);
  return WorkflowEngine(service);
});

final workflowControllerProvider =
    StateNotifierProvider<WorkflowController, WorkflowState>((ref) {
  final service = ref.watch(workflowEngineServiceProvider);
  return WorkflowController(service);
});
