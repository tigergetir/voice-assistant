import '../../../alarm/domain/services/alarm_engine_service.dart';
import '../../../command/entities/command_analysis_result.dart';
import '../../../command/entities/command_intent.dart';
import '../../entities/action_result_entity.dart';
import 'base_action_handler.dart';

class SetAlarmHandler implements BaseActionHandler {
  final AlarmEngineService _alarmEngineService;

  SetAlarmHandler(this._alarmEngineService);

  @override
  String get name => 'SetAlarmHandler';

  @override
  bool canHandle(CommandIntent intent, Map<String, dynamic> parameters) {
    return intent == CommandIntent.setAlarm;
  }

  @override
  Future<bool> validate(CommandAnalysisResult commandResult) async {
    return commandResult.intentCode == CommandIntent.setAlarm.code;
  }

  @override
  Future<ActionResultEntity> execute(CommandAnalysisResult commandResult) async {
    final stopwatch = Stopwatch()..start();
    final result = await _alarmEngineService.processAlarmCommand(commandResult.originalText);
    stopwatch.stop();

    return ActionResultEntity(
      success: result.success,
      status: result.success ? 'SUCCESS' : 'FAILED',
      message: result.responseMessage,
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
