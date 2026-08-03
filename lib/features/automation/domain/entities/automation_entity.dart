import 'package:equatable/equatable.dart';
import 'automation_step_entity.dart';
import 'automation_trigger_type.dart';

class AutomationEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final bool enabled;
  final AutomationTriggerType triggerType;
  final List<AutomationStepEntity> steps;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastExecuted;
  final int executionCount;

  const AutomationEntity({
    required this.id,
    required this.name,
    required this.description,
    this.enabled = true,
    this.triggerType = AutomationTriggerType.voiceCommand,
    required this.steps,
    required this.createdAt,
    required this.updatedAt,
    this.lastExecuted,
    this.executionCount = 0,
  });

  AutomationEntity copyWith({
    String? id,
    String? name,
    String? description,
    bool? enabled,
    AutomationTriggerType? triggerType,
    List<AutomationStepEntity>? steps,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastExecuted,
    int? executionCount,
  }) {
    return AutomationEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      enabled: enabled ?? this.enabled,
      triggerType: triggerType ?? this.triggerType,
      steps: steps ?? this.steps,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastExecuted: lastExecuted ?? this.lastExecuted,
      executionCount: executionCount ?? this.executionCount,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        enabled,
        triggerType,
        steps,
        createdAt,
        updatedAt,
        lastExecuted,
        executionCount,
      ];
}
