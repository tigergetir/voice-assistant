import 'package:equatable/equatable.dart';

enum AutomationActionTypeIntent {
  runByName,
  stopRunning,
  listAll,
  unknown,
}

class AutomationQueryPayload extends Equatable {
  final AutomationActionTypeIntent actionType;
  final String? macroName;
  final String? targetId;

  const AutomationQueryPayload({
    required this.actionType,
    this.macroName,
    this.targetId,
  });

  @override
  List<Object?> get props => [actionType, macroName, targetId];
}
