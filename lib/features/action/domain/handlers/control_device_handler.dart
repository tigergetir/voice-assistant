import '../../../command/entities/command_analysis_result.dart';
import '../../../command/entities/command_intent.dart';
import '../../../device_control/domain/services/device_control_engine_service.dart';
import '../../entities/action_result_entity.dart';
import 'base_action_handler.dart';

class ControlDeviceHandler implements BaseActionHandler {
  final DeviceControlEngineService _deviceControlEngineService;

  ControlDeviceHandler(this._deviceControlEngineService);

  @override
  String get name => 'ControlDeviceHandler';

  @override
  bool canHandle(CommandIntent intent, Map<String, dynamic> parameters) {
    return intent == CommandIntent.controlDevice;
  }

  @override
  Future<bool> validate(CommandAnalysisResult commandResult) async {
    return commandResult.intentCode == CommandIntent.controlDevice.code;
  }

  @override
  Future<ActionResultEntity> execute(CommandAnalysisResult commandResult) async {
    final stopwatch = Stopwatch()..start();
    final result = await _deviceControlEngineService.processDeviceCommand(commandResult.originalText);
    stopwatch.stop();

    return ActionResultEntity(
      success: result.success,
      status: result.status,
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
