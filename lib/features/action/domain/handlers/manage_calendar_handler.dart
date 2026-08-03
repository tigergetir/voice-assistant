import '../../../calendar/domain/services/calendar_engine_service.dart';
import '../../../command/entities/command_analysis_result.dart';
import '../../../command/entities/command_intent.dart';
import '../../entities/action_result_entity.dart';
import 'base_action_handler.dart';

class ManageCalendarHandler implements BaseActionHandler {
  final CalendarEngineService _calendarEngineService;

  ManageCalendarHandler(this._calendarEngineService);

  @override
  String get name => 'ManageCalendarHandler';

  @override
  bool canHandle(CommandIntent intent, Map<String, dynamic> parameters) {
    return intent == CommandIntent.manageCalendar;
  }

  @override
  Future<bool> validate(CommandAnalysisResult commandResult) async {
    return commandResult.intentCode == CommandIntent.manageCalendar.code;
  }

  @override
  Future<ActionResultEntity> execute(CommandAnalysisResult commandResult) async {
    final stopwatch = Stopwatch()..start();
    final result = await _calendarEngineService.processCalendarCommand(commandResult.originalText);
    stopwatch.stop();

    return ActionResultEntity(
      success: result.success,
      status: result.status,
      message: result.message,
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
