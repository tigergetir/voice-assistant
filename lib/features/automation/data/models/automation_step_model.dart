import '../../domain/entities/automation_action_type.dart';
import '../../domain/entities/automation_step_entity.dart';

class AutomationStepModel {
  final int order;
  final String actionName;
  final Map<String, dynamic> parameters;
  final int timeoutSeconds;
  final int retryCount;
  final bool continueOnError;

  const AutomationStepModel({
    required this.order,
    required this.actionName,
    required this.parameters,
    required this.timeoutSeconds,
    required this.retryCount,
    required this.continueOnError,
  });

  factory AutomationStepModel.fromEntity(AutomationStepEntity entity) {
    return AutomationStepModel(
      order: entity.order,
      actionName: entity.action.name,
      parameters: entity.parameters,
      timeoutSeconds: entity.timeout.inSeconds,
      retryCount: entity.retryCount,
      continueOnError: entity.continueOnError,
    );
  }

  AutomationStepEntity toEntity() {
    final actionEnum = AutomationActionType.values.firstWhere(
      (a) => a.name == actionName,
      orElse: () => AutomationActionType.speak,
    );

    return AutomationStepEntity(
      order: order,
      action: actionEnum,
      parameters: parameters,
      timeout: Duration(seconds: timeoutSeconds),
      retryCount: retryCount,
      continueOnError: continueOnError,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'order': order,
      'actionName': actionName,
      'parameters': parameters,
      'timeoutSeconds': timeoutSeconds,
      'retryCount': retryCount,
      'continueOnError': continueOnError,
    };
  }

  factory AutomationStepModel.fromJson(Map<String, dynamic> json) {
    return AutomationStepModel(
      order: json['order'] as int? ?? 1,
      actionName: json['actionName'] as String? ?? 'speak',
      parameters: Map<String, dynamic>.from(json['parameters'] as Map? ?? {}),
      timeoutSeconds: json['timeoutSeconds'] as int? ?? 5,
      retryCount: json['retryCount'] as int? ?? 1,
      continueOnError: json['continueOnError'] as bool? ?? true,
    );
  }
}
