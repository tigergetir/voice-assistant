import 'package:equatable/equatable.dart';
import '../../domain/entities/automation_entity.dart';
import '../../domain/entities/automation_result.dart';

class AutomationState extends Equatable {
  final List<AutomationEntity> automations;
  final AutomationEntity? lastExecutedMacro;
  final AutomationResult? lastResult;
  final bool isLoading;
  final String? lastQuery;

  const AutomationState({
    this.automations = const [],
    this.lastExecutedMacro,
    this.lastResult,
    this.isLoading = false,
    this.lastQuery,
  });

  AutomationState copyWith({
    List<AutomationEntity>? automations,
    AutomationEntity? lastExecutedMacro,
    AutomationResult? lastResult,
    bool? isLoading,
    String? lastQuery,
  }) {
    return AutomationState(
      automations: automations ?? this.automations,
      lastExecutedMacro: lastExecutedMacro ?? this.lastExecutedMacro,
      lastResult: lastResult ?? this.lastResult,
      isLoading: isLoading ?? this.isLoading,
      lastQuery: lastQuery ?? this.lastQuery,
    );
  }

  @override
  List<Object?> get props => [
        automations,
        lastExecutedMacro,
        lastResult,
        isLoading,
        lastQuery,
      ];
}
