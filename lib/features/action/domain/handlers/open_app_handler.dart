import '../../../command/entities/command_analysis_result.dart';
import '../../../command/entities/command_intent.dart';
import '../../entities/action_result_entity.dart';
import '../../services/app_launcher_service.dart';
import 'base_action_handler.dart';

class OpenAppHandler implements BaseActionHandler {
  final AppLauncherService _launcherService;

  OpenAppHandler(this._launcherService);

  @override
  String get name => 'OpenAppHandler';

  @override
  bool canHandle(CommandIntent intent, Map<String, dynamic> parameters) {
    return intent == CommandIntent.openApp;
  }

  @override
  Future<bool> validate(CommandAnalysisResult commandResult) async {
    return commandResult.intentCode == CommandIntent.openApp.code;
  }

  @override
  Future<ActionResultEntity> execute(CommandAnalysisResult commandResult) async {
    final stopwatch = Stopwatch()..start();
    final appName = commandResult.parameters['app']?.toString() ?? 'App';
    final query = commandResult.parameters['query']?.toString() ??
        commandResult.parameters['target']?.toString();

    final success = await _launcherService.launchApp(appName, query: query);
    stopwatch.stop();

    final message = (query != null && query.isNotEmpty)
        ? (success
            ? '$appName üzerinden "$query" aranıyor ve çalınıyor...'
            : '$appName uygulaması cihazda bulunamadı.')
        : (success
            ? '$appName uygulaması başlatıldı.'
            : '$appName uygulaması cihazda doğrudan bulunamadı, tarayıcıda arandı.');

    return ActionResultEntity(
      success: success,
      status: success ? 'SUCCESS' : 'WARNING',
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
