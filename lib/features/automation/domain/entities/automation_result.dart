import 'package:equatable/equatable.dart';

class AutomationResult extends Equatable {
  final bool success;
  final int executedSteps;
  final int failedSteps;
  final Duration executionTime;
  final String status;
  final List<String> logs;

  const AutomationResult({
    required this.success,
    required this.executedSteps,
    required this.failedSteps,
    required this.executionTime,
    required this.status,
    this.logs = const [],
  });

  factory AutomationResult.successful({
    required int executedSteps,
    required Duration executionTime,
    List<String> logs = const [],
  }) {
    return AutomationResult(
      success: true,
      executedSteps: executedSteps,
      failedSteps: 0,
      executionTime: executionTime,
      status: 'SUCCESS',
      logs: logs,
    );
  }

  factory AutomationResult.failure({
    required int executedSteps,
    required int failedSteps,
    required Duration executionTime,
    required String status,
    List<String> logs = const [],
  }) {
    return AutomationResult(
      success: false,
      executedSteps: executedSteps,
      failedSteps: failedSteps,
      executionTime: executionTime,
      status: status,
      logs: logs,
    );
  }

  @override
  List<Object?> get props => [
        success,
        executedSteps,
        failedSteps,
        executionTime,
        status,
        logs,
      ];
}
