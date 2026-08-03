import '../../../command/entities/command_analysis_result.dart';
import '../../../command/entities/command_intent.dart';
import '../../../file_system/domain/services/file_engine_service.dart';
import '../../entities/action_result_entity.dart';
import 'base_action_handler.dart';

class ManageFilesHandler implements BaseActionHandler {
  final FileEngineService _fileEngineService;

  ManageFilesHandler(this._fileEngineService);

  @override
  String get name => 'ManageFilesHandler';

  @override
  bool canHandle(CommandIntent intent, Map<String, dynamic> parameters) {
    return intent == CommandIntent.manageFiles;
  }

  @override
  Future<bool> validate(CommandAnalysisResult commandResult) async {
    return commandResult.intentCode == CommandIntent.manageFiles.code;
  }

  @override
  Future<ActionResultEntity> execute(CommandAnalysisResult commandResult) async {
    final stopwatch = Stopwatch()..start();
    final result = await _fileEngineService.processFileCommand(commandResult.originalText);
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
