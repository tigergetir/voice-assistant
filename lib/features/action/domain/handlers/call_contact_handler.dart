import '../../../command/entities/command_analysis_result.dart';
import '../../../command/entities/command_intent.dart';
import '../../../phone/domain/services/phone_engine_service.dart';
import '../../entities/action_result_entity.dart';
import 'base_action_handler.dart';

class CallContactHandler implements BaseActionHandler {
  final PhoneEngineService _phoneEngineService;

  CallContactHandler(this._phoneEngineService);

  @override
  String get name => 'CallContactHandler';

  @override
  bool canHandle(CommandIntent intent, Map<String, dynamic> parameters) {
    return intent == CommandIntent.callContact;
  }

  @override
  Future<bool> validate(CommandAnalysisResult commandResult) async {
    return commandResult.intentCode == CommandIntent.callContact.code;
  }

  @override
  Future<ActionResultEntity> execute(CommandAnalysisResult commandResult) async {
    final stopwatch = Stopwatch()..start();
    final callResult = await _phoneEngineService.makeCallFromCommand(commandResult.originalText);
    stopwatch.stop();

    return ActionResultEntity(
      success: callResult.success,
      status: callResult.success ? 'SUCCESS' : 'FAILED',
      message: callResult.responseMessage ?? callResult.status.label,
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
