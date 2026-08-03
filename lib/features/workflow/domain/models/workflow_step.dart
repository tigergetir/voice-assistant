import '../entities/workflow_action_type.dart';

class WorkflowStep {
  final int order;
  final WorkflowActionType actionType;
  final String target;
  final Map<String, dynamic> parameters;
  final Duration timeout;
  final int retryCount;
  final bool continueOnError;
  final String? condition;

  const WorkflowStep({
    required this.order,
    required this.actionType,
    required this.target,
    this.parameters = const {},
    this.timeout = const Duration(seconds: 5),
    this.retryCount = 0,
    this.continueOnError = false,
    this.condition,
  });

  WorkflowStep copyWith({
    int? order,
    WorkflowActionType? actionType,
    String? target,
    Map<String, dynamic>? parameters,
    Duration? timeout,
    int? retryCount,
    bool? continueOnError,
    String? condition,
  }) {
    return WorkflowStep(
      order: order ?? this.order,
      actionType: actionType ?? this.actionType,
      target: target ?? this.target,
      parameters: parameters ?? this.parameters,
      timeout: timeout ?? this.timeout,
      retryCount: retryCount ?? this.retryCount,
      continueOnError: continueOnError ?? this.continueOnError,
      condition: condition ?? this.condition,
    );
  }
}
