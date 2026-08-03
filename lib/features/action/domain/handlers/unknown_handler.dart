import '../../../command/entities/command_analysis_result.dart';
import '../../../command/entities/command_intent.dart';
import '../../entities/action_result_entity.dart';
import 'base_action_handler.dart';

class UnknownHandler implements BaseActionHandler {
  @override
  String get name => 'UnknownHandler';

  @override
  bool canHandle(CommandIntent intent, Map<String, dynamic> parameters) {
    return true; // Fallback handler matching everything else
  }

  @override
  Future<bool> validate(CommandAnalysisResult commandResult) async {
    return true;
  }

  @override
  Future<ActionResultEntity> execute(CommandAnalysisResult commandResult) async {
    final stopwatch = Stopwatch()..start();
    stopwatch.stop();

    return ActionResultEntity(
      success: false,
      status: 'UNSUPPORTED',
      message: 'Bu işlem henüz cihaz üzerinde çalıştırılamıyor.',
      executionTime: stopwatch.elapsed,
      intentCode: commandResult.intentCode,
      handlerName: name,
      error: 'No active hardware handler for ${commandResult.intentCode}',
    );
  }

  @override
  Future<void> rollback() async {}

  @override
  void dispose() {}
}
