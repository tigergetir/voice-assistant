import '../../../command/entities/command_analysis_result.dart';
import '../../../command/entities/command_intent.dart';
import '../../../sms/domain/services/sms_engine_service.dart';
import '../../entities/action_result_entity.dart';
import 'base_action_handler.dart';

class SendSmsHandler implements BaseActionHandler {
  final SMSEngineService _smsEngineService;

  SendSmsHandler(this._smsEngineService);

  @override
  String get name => 'SendSmsHandler';

  @override
  bool canHandle(CommandIntent intent, Map<String, dynamic> parameters) {
    return intent == CommandIntent.sendSms;
  }

  @override
  Future<bool> validate(CommandAnalysisResult commandResult) async {
    return commandResult.intentCode == CommandIntent.sendSms.code;
  }

  @override
  Future<ActionResultEntity> execute(CommandAnalysisResult commandResult) async {
    final stopwatch = Stopwatch()..start();
    final smsResult = await _smsEngineService.sendSmsFromCommand(commandResult.originalText);
    stopwatch.stop();

    return ActionResultEntity(
      success: smsResult.success,
      status: smsResult.success ? 'SUCCESS' : 'FAILED',
      message: smsResult.responseMessage ?? smsResult.status.label,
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
