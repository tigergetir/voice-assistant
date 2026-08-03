import '../../../command/entities/command_analysis_result.dart';
import '../../../command/entities/command_intent.dart';
import '../../entities/action_result_entity.dart';
import '../../services/app_launcher_service.dart';
import 'base_action_handler.dart';

class OpenDialerHandler implements BaseActionHandler {
  final AppLauncherService _launcherService;

  OpenDialerHandler(this._launcherService);

  @override
  String get name => 'OpenDialerHandler';

  @override
  bool canHandle(CommandIntent intent, Map<String, dynamic> parameters) {
    return intent == CommandIntent.callContact || intent == CommandIntent.sendSms;
  }

  @override
  Future<bool> validate(CommandAnalysisResult commandResult) async {
    return true;
  }

  @override
  Future<ActionResultEntity> execute(CommandAnalysisResult commandResult) async {
    final stopwatch = Stopwatch()..start();
    final contact = commandResult.parameters['contact']?.toString();
    final success = await _launcherService.launchDialer(contact);
    stopwatch.stop();

    return ActionResultEntity(
      success: success,
      status: success ? 'SUCCESS' : 'WARNING',
      message: success
          ? (contact != null ? '$contact aranıyor...' : 'Arama ekranı açıldı.')
          : 'Arama arayüzü başlatıldı.',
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
