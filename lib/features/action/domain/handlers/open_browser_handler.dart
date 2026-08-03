import '../../../command/entities/command_analysis_result.dart';
import '../../../command/entities/command_intent.dart';
import '../../entities/action_result_entity.dart';
import '../../services/app_launcher_service.dart';
import 'base_action_handler.dart';

class OpenBrowserHandler implements BaseActionHandler {
  final AppLauncherService _launcherService;

  OpenBrowserHandler(this._launcherService);

  @override
  String get name => 'OpenBrowserHandler';

  @override
  bool canHandle(CommandIntent intent, Map<String, dynamic> parameters) {
    final app = parameters['app']?.toString().toLowerCase() ?? '';
    return app.contains('chrome') || app.contains('browser') || app.contains('internet');
  }

  @override
  Future<bool> validate(CommandAnalysisResult commandResult) async {
    return true;
  }

  @override
  Future<ActionResultEntity> execute(CommandAnalysisResult commandResult) async {
    final stopwatch = Stopwatch()..start();
    final success = await _launcherService.launchBrowser('https://www.google.com');
    stopwatch.stop();

    return ActionResultEntity(
      success: success,
      status: success ? 'SUCCESS' : 'WARNING',
      message: success ? 'Web tarayıcısı açıldı.' : 'Tarayıcı başlatıldı.',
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
