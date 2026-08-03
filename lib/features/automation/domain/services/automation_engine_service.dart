import '../../../../core/utils/logger/app_logger.dart';
import '../entities/automation_entity.dart';
import '../entities/automation_query_payload.dart';
import '../entities/automation_result.dart';
import '../executor/automation_executor.dart';
import '../parser/automation_parser.dart';
import '../repository/automation_repository.dart';

class AutomationEngineService {
  final AutomationRepository repository;
  final AutomationExecutor executor;

  AutomationEngineService({
    required this.repository,
    required this.executor,
  });

  Future<void> init() async {
    AppLogger.info('AutomationEngineService initialized.');
  }

  /// Processes automation and macro execution commands
  Future<AutomationResult> processAutomationCommand(String commandText) async {
    final stopwatch = Stopwatch()..start();
    final payload = AutomationParser.parse(commandText);

    switch (payload.actionType) {
      case AutomationActionTypeIntent.runByName:
        final macro = await repository.getAutomationByName(payload.macroName ?? 'Oyun Modu');
        if (macro == null) {
          stopwatch.stop();
          return AutomationResult.failure(
            executedSteps: 0,
            failedSteps: 1,
            executionTime: stopwatch.elapsed,
            status: 'MACRO_NOT_FOUND',
            logs: ['"${payload.macroName}" isimli otomasyon bulunamadı.'],
          );
        }
        return await runAutomation(macro, stopwatch);

      case AutomationActionTypeIntent.listAll:
        final list = await repository.getAllAutomations();
        stopwatch.stop();
        final names = list.map((a) => a.name).join(', ');
        return AutomationResult.successful(
          executedSteps: list.length,
          executionTime: stopwatch.elapsed,
          logs: ['Kayıtlı otomasyonlar: $names'],
        );

      case AutomationActionTypeIntent.stopRunning:
        stopwatch.stop();
        return AutomationResult.successful(
          executedSteps: 0,
          executionTime: stopwatch.elapsed,
          logs: ['Çalışan otomasyonlar durduruldu.'],
        );

      case AutomationActionTypeIntent.unknown:
      default:
        stopwatch.stop();
        return AutomationResult.failure(
          executedSteps: 0,
          failedSteps: 1,
          executionTime: stopwatch.elapsed,
          status: 'UNKNOWN_COMMAND',
          logs: ['Otomasyon komutu anlaşılamadı. Lütfen "Oyun modunu çalıştır" şeklinde belirtin.'],
        );
    }
  }

  Future<AutomationResult> runAutomation(AutomationEntity macro, Stopwatch stopwatch) async {
    AppLogger.info('Starting Automation Macro: "${macro.name}" (${macro.steps.length} steps)');

    final result = await executor.executeSequence(macro.steps);
    await repository.updateExecutionMetrics(macro.id);
    stopwatch.stop();

    if (result.success) {
      return AutomationResult.successful(
        executedSteps: result.executedSteps,
        executionTime: stopwatch.elapsed,
        logs: [
          '${macro.name} otomasyonu ${result.executedSteps} adımda başarıyla çalıştırıldı.',
          ...result.logs,
        ],
      );
    } else {
      return AutomationResult.failure(
        executedSteps: result.executedSteps,
        failedSteps: result.failedSteps,
        executionTime: stopwatch.elapsed,
        status: result.status,
        logs: [
          '${macro.name} otomasyonu tamamlanamadı.',
          ...result.logs,
        ],
      );
    }
  }

  Future<AutomationResult> runAutomationById(String id) async {
    final stopwatch = Stopwatch()..start();
    final macro = await repository.getAutomationById(id);
    if (macro == null) {
      stopwatch.stop();
      return AutomationResult.failure(
        executedSteps: 0,
        failedSteps: 1,
        executionTime: stopwatch.elapsed,
        status: 'MACRO_NOT_FOUND',
        logs: ['ID=$id olan otomasyon bulunamadı.'],
      );
    }
    return await runAutomation(macro, stopwatch);
  }

  Future<List<AutomationEntity>> getAllAutomations() async {
    return await repository.getAllAutomations();
  }

  Future<void> dispose() async {}
}
