import '../../command/entities/command_analysis_result.dart';
import '../../command/entities/command_intent.dart';
import '../../../core/utils/logger/app_logger.dart';
import '../domain/handlers/base_action_handler.dart';
import '../domain/handlers/unknown_handler.dart';
import '../entities/action_result_entity.dart';

class ActionDispatcher {
  final List<BaseActionHandler> _handlers = [];

  List<BaseActionHandler> get registeredHandlers => List.unmodifiable(_handlers);

  void registerHandler(BaseActionHandler handler) {
    _handlers.removeWhere((h) => h.name == handler.name);
    _handlers.add(handler);
    AppLogger.info('ActionDispatcher registered handler: ${handler.name}');
  }

  Future<ActionResultEntity> dispatch(CommandAnalysisResult commandResult) async {
    final stopwatch = Stopwatch()..start();

    // Map intent string code back to CommandIntent enum
    final intent = CommandIntent.values.firstWhere(
      (e) => e.code == commandResult.intentCode,
      orElse: () => CommandIntent.unknown,
    );

    BaseActionHandler targetHandler = UnknownHandler();

    for (final handler in _handlers) {
      if (handler is UnknownHandler) continue;
      if (handler.canHandle(intent, commandResult.parameters)) {
        targetHandler = handler;
        break;
      }
    }

    AppLogger.info('ActionDispatcher selected handler: ${targetHandler.name} for intent: ${commandResult.intentCode}');

    try {
      final isValid = await targetHandler.validate(commandResult);
      if (!isValid) {
        stopwatch.stop();
        return ActionResultEntity.failure(
          message: 'İşlem parametre doğrulaması başarısız oldu.',
          intentCode: commandResult.intentCode,
          handlerName: targetHandler.name,
          executionTime: stopwatch.elapsed,
        );
      }

      final result = await targetHandler.execute(commandResult);
      stopwatch.stop();

      AppLogger.info(
        'Action Execution Result [${result.status}]: ${result.message} (Time: ${result.executionTime.inMilliseconds}ms)',
      );

      return result;
    } catch (e, stackTrace) {
      stopwatch.stop();
      AppLogger.error('Action execution failed', e, stackTrace);

      return ActionResultEntity.failure(
        message: 'Eylem çalıştırılırken beklenmeyen bir hata oluştu.',
        intentCode: commandResult.intentCode,
        handlerName: targetHandler.name,
        error: e.toString(),
        executionTime: stopwatch.elapsed,
      );
    }
  }

  void dispose() {
    for (final handler in _handlers) {
      handler.dispose();
    }
    _handlers.clear();
  }
}
