import '../../../command/entities/command_analysis_result.dart';
import '../../../command/entities/command_intent.dart';
import '../../entities/action_result_entity.dart';
import '../../services/app_launcher_service.dart';
import 'base_action_handler.dart';

class OpenSettingsHandler implements BaseActionHandler {
  final AppLauncherService _launcherService;

  OpenSettingsHandler(this._launcherService);

  @override
  String get name => 'OpenSettingsHandler';

  @override
  bool canHandle(CommandIntent intent, Map<String, dynamic> parameters) {
    return parameters['app']?.toString().toLowerCase().contains('ayar') == true;
  }

  @override
  Future<bool> validate(CommandAnalysisResult commandResult) async {
    return true;
  }

  @override
  Future<ActionResultEntity> execute(CommandAnalysisResult commandResult) async {
    final stopwatch = Stopwatch()..start();
    final success = await _launcherService.launchSettings();
    stopwatch.stop();

    return ActionResultEntity(
      success: success,
      status: success ? 'SUCCESS' : 'WARNING',
      message: success ? 'Cihaz ayarları açıldı.' : 'Ayarlar arayüzü başlatıldı.',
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
