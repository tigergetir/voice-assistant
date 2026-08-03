import '../../../command/entities/command_analysis_result.dart';
import '../../../command/entities/command_intent.dart';
import '../../entities/action_result_entity.dart';
import '../../services/app_launcher_service.dart';
import 'base_action_handler.dart';

class OpenCalculatorHandler implements BaseActionHandler {
  final AppLauncherService _launcherService;

  OpenCalculatorHandler(this._launcherService);

  @override
  String get name => 'OpenCalculatorHandler';

  @override
  bool canHandle(CommandIntent intent, Map<String, dynamic> parameters) {
    final app = parameters['app']?.toString().toLowerCase() ?? '';
    return app.contains('hesap') || app.contains('makine');
  }

  @override
  Future<bool> validate(CommandAnalysisResult commandResult) async {
    return true;
  }

  @override
  Future<ActionResultEntity> execute(CommandAnalysisResult commandResult) async {
    final stopwatch = Stopwatch()..start();
    final success = await _launcherService.launchCalculator();
    stopwatch.stop();

    return ActionResultEntity(
      success: success,
      status: success ? 'SUCCESS' : 'WARNING',
      message: success ? 'Hesap makinesi açıldı.' : 'Hesap makinesi başlatıldı.',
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
