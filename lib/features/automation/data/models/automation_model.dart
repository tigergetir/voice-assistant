import '../../domain/entities/automation_entity.dart';
import '../../domain/entities/automation_trigger_type.dart';
import 'automation_step_model.dart';

class AutomationModel {
  final String id;
  final String name;
  final String description;
  final bool enabled;
  final String triggerTypeName;
  final List<AutomationStepModel> steps;
  final String createdAtIso;
  final String updatedAtIso;
  final String? lastExecutedIso;
  final int executionCount;

  const AutomationModel({
    required this.id,
    required this.name,
    required this.description,
    required this.enabled,
    required this.triggerTypeName,
    required this.steps,
    required this.createdAtIso,
    required this.updatedAtIso,
    this.lastExecutedIso,
    required this.executionCount,
  });

  factory AutomationModel.fromEntity(AutomationEntity entity) {
    return AutomationModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      enabled: entity.enabled,
      triggerTypeName: entity.triggerType.name,
      steps: entity.steps.map((s) => AutomationStepModel.fromEntity(s)).toList(),
      createdAtIso: entity.createdAt.toIso8601String(),
      updatedAtIso: entity.updatedAt.toIso8601String(),
      lastExecutedIso: entity.lastExecuted?.toIso8601String(),
      executionCount: entity.executionCount,
    );
  }

  AutomationEntity toEntity() {
    final triggerEnum = AutomationTriggerType.values.firstWhere(
      (t) => t.name == triggerTypeName,
      orElse: () => AutomationTriggerType.voiceCommand,
    );

    return AutomationEntity(
      id: id,
      name: name,
      description: description,
      enabled: enabled,
      triggerType: triggerEnum,
      steps: steps.map((s) => s.toEntity()).toList(),
      createdAt: DateTime.tryParse(createdAtIso) ?? DateTime.now(),
      updatedAt: DateTime.tryParse(updatedAtIso) ?? DateTime.now(),
      lastExecuted: lastExecutedIso != null ? DateTime.tryParse(lastExecutedIso!) : null,
      executionCount: executionCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'enabled': enabled,
      'triggerTypeName': triggerTypeName,
      'steps': steps.map((s) => s.toJson()).toList(),
      'createdAtIso': createdAtIso,
      'updatedAtIso': updatedAtIso,
      'lastExecutedIso': lastExecutedIso,
      'executionCount': executionCount,
    };
  }

  factory AutomationModel.fromJson(Map<String, dynamic> json) {
    return AutomationModel(
      id: json['id'] as String? ?? 'auto_0',
      name: json['name'] as String? ?? 'Otomasyon',
      description: json['description'] as String? ?? '',
      enabled: json['enabled'] as bool? ?? true,
      triggerTypeName: json['triggerTypeName'] as String? ?? 'voiceCommand',
      steps: (json['steps'] as List? ?? [])
          .map((e) => AutomationStepModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      createdAtIso: json['createdAtIso'] as String? ?? DateTime.now().toIso8601String(),
      updatedAtIso: json['updatedAtIso'] as String? ?? DateTime.now().toIso8601String(),
      lastExecutedIso: json['lastExecutedIso'] as String?,
      executionCount: json['executionCount'] as int? ?? 0,
    );
  }
}
