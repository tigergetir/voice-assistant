import '../entities/workflow_trigger_type.dart';
import 'workflow_step.dart';

class WorkflowModel {
  final String id;
  final String name;
  final String description;
  final bool enabled;
  final WorkflowTriggerType trigger;
  final List<WorkflowStep> steps;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastExecution;
  final int executionCount;

  const WorkflowModel({
    required this.id,
    required this.name,
    required this.description,
    this.enabled = true,
    required this.trigger,
    required this.steps,
    required this.createdAt,
    required this.updatedAt,
    this.lastExecution,
    this.executionCount = 0,
  });

  WorkflowModel copyWith({
    String? id,
    String? name,
    String? description,
    bool? enabled,
    WorkflowTriggerType? trigger,
    List<WorkflowStep>? steps,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastExecution,
    int? executionCount,
  }) {
    return WorkflowModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      enabled: enabled ?? this.enabled,
      trigger: trigger ?? this.trigger,
      steps: steps ?? this.steps,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastExecution: lastExecution ?? this.lastExecution,
      executionCount: executionCount ?? this.executionCount,
    );
  }
}
