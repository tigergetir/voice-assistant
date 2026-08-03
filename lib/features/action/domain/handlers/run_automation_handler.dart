import '../../../automation/domain/services/automation_engine_service.dart';
import '../../../command/entities/command_analysis_result.dart';
import '../../../command/entities/command_intent.dart';
import '../../entities/action_result_entity.dart';
import 'base_action_handler.dart';

class RunAutomationHandler implements BaseActionHandler {
  final AutomationEngineService _automationEngineService;

  RunAutomationHandler(this._automationEngineService);

  @override
  String get name => 'RunAutomationHandler';

  @override
  bool canHandle(CommandIntent intent, Map<String, dynamic> parameters) {
    return intent == CommandIntent.runAutomation;
  }

  @override
  Future<bool> validate(CommandAnalysisResult commandResult) async {
    return commandResult.intentCode == CommandIntent.runAutomation.code;
  }

  @override
  Future<ActionResultEntity> execute(CommandAnalysisResult commandResult) async {
    final stopwatch = Stopwatch()..start();
    final result = await _automationEngineService.processAutomationCommand(commandResult.originalText);
    stopwatch.stop();

    final message = result.logs.isNotEmpty ? result.logs.first : 'Otomasyon çalıştırıldı.';

    return ActionResultEntity(
      success: result.success,
      status: result.status,
      message: message,
      executionTime: stopwatch.elapsed,
      intentCode: commandResult.intentCode,
      handlerName: name,
    );
  }

  @override
  Future<void> rollback() async {}

  @override
  void dispose() {}
}
