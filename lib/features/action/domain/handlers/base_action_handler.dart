import '../../../command/entities/command_analysis_result.dart';
import '../../../command/entities/command_intent.dart';
import '../../entities/action_result_entity.dart';

abstract class BaseActionHandler {
  String get name;

  /// Returns true if this handler can process the given intent and parameters.
  bool canHandle(CommandIntent intent, Map<String, dynamic> parameters);

  /// Validates parameters before execution.
  Future<bool> validate(CommandAnalysisResult commandResult);

  /// Executes the target system action.
  Future<ActionResultEntity> execute(CommandAnalysisResult commandResult);

  /// Rollbacks action state if needed.
  Future<void> rollback();

  /// Disposes handler resources.
  void dispose();
}
