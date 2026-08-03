import '../../../command/entities/command_analysis_result.dart';
import '../../../command/entities/command_intent.dart';
import '../../entities/action_result_entity.dart';
import '../../services/app_launcher_service.dart';
import 'base_action_handler.dart';

class OpenCameraHandler implements BaseActionHandler {
  final AppLauncherService _launcherService;

  OpenCameraHandler(this._launcherService);

  @override
  String get name => 'OpenCameraHandler';

  @override
  bool canHandle(CommandIntent intent, Map<String, dynamic> parameters) {
    return intent == CommandIntent.openCamera;
  }

  @override
  Future<bool> validate(CommandAnalysisResult commandResult) async {
    return commandResult.intentCode == CommandIntent.openCamera.code;
  }

  @override
  Future<ActionResultEntity> execute(CommandAnalysisResult commandResult) async {
    final stopwatch = Stopwatch()..start();
    final success = await _launcherService.launchCamera();
    stopwatch.stop();

    return ActionResultEntity(
      success: success,
      status: success ? 'SUCCESS' : 'WARNING',
      message: success ? 'Kamera uygulaması açıldı.' : 'Kamera arayüzü başlatıldı.',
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
