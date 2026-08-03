class WorkflowExecutionHistory {
  final String id;
  final String workflowId;
  final String workflowName;
  final DateTime startTime;
  final DateTime endTime;
  final bool isSuccess;
  final int executedStepsCount;
  final List<String> failedSteps;
  final int durationMs;
  final String? errorMessage;

  const WorkflowExecutionHistory({
    required this.id,
    required this.workflowId,
    required this.workflowName,
    required this.startTime,
    required this.endTime,
    required this.isSuccess,
    required this.executedStepsCount,
    this.failedSteps = const [],
    required this.durationMs,
    this.errorMessage,
  });
}
