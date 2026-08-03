import 'package:equatable/equatable.dart';
import 'automation_action_type.dart';

class AutomationStepEntity extends Equatable {
  final int order;
  final AutomationActionType action;
  final Map<String, dynamic> parameters;
  final Duration timeout;
  final int retryCount;
  final bool continueOnError;

  const AutomationStepEntity({
    required this.order,
    required this.action,
    required this.parameters,
    this.timeout = const Duration(seconds: 5),
    this.retryCount = 1,
    this.continueOnError = true,
  });

  AutomationStepEntity copyWith({
    int? order,
    AutomationActionType? action,
    Map<String, dynamic>? parameters,
    Duration? timeout,
    int? retryCount,
    bool? continueOnError,
  }) {
    return AutomationStepEntity(
      order: order ?? this.order,
      action: action ?? this.action,
      parameters: parameters ?? this.parameters,
      timeout: timeout ?? this.timeout,
      retryCount: retryCount ?? this.retryCount,
      continueOnError: continueOnError ?? this.continueOnError,
    );
  }

  @override
  List<Object?> get props => [
        order,
        action,
        parameters,
        timeout,
        retryCount,
        continueOnError,
      ];
}
