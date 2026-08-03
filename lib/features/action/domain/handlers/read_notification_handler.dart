import '../../../command/entities/command_analysis_result.dart';
import '../../../command/entities/command_intent.dart';
import '../../../notification/domain/services/notification_engine_service.dart';
import '../../entities/action_result_entity.dart';
import 'base_action_handler.dart';

class ReadNotificationHandler implements BaseActionHandler {
  final NotificationEngineService _notificationEngineService;

  ReadNotificationHandler(this._notificationEngineService);

  @override
  String get name => 'ReadNotificationHandler';

  @override
  bool canHandle(CommandIntent intent, Map<String, dynamic> parameters) {
    return intent == CommandIntent.readNotification;
  }

  @override
  Future<bool> validate(CommandAnalysisResult commandResult) async {
    return commandResult.intentCode == CommandIntent.readNotification.code;
  }

  @override
  Future<ActionResultEntity> execute(CommandAnalysisResult commandResult) async {
    final stopwatch = Stopwatch()..start();
    final responseMessage = await _notificationEngineService.processNotificationCommand(commandResult.originalText);
    stopwatch.stop();

    return ActionResultEntity(
      success: true,
      status: 'SUCCESS',
      message: responseMessage,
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
