import '../../../../core/utils/logger/app_logger.dart';
import '../../../action/services/action_engine_service.dart';
import '../../../command/entities/command_analysis_result.dart';
import '../entities/automation_action_type.dart';
import '../entities/automation_result.dart';
import '../entities/automation_step_entity.dart';

class AutomationExecutor {
  final ActionEngineService actionEngineService;

  AutomationExecutor({required this.actionEngineService});

  /// Sequential step execution orchestrator
  Future<AutomationResult> executeSequence(List<AutomationStepEntity> steps) async {
    final stopwatch = Stopwatch()..start();
    final logs = <String>[];
    int executedCount = 0;
    int failedCount = 0;

    if (steps.isEmpty) {
      stopwatch.stop();
      return AutomationResult.successful(
        executedSteps: 0,
        executionTime: stopwatch.elapsed,
        logs: const ['Çalıştırılacak adım bulunamadı.'],
      );
    }

    final sortedSteps = List<AutomationStepEntity>.from(steps)
      ..sort((a, b) => a.order.compareTo(b.order));

    for (final step in sortedSteps) {
      final stepLog = 'Adım ${step.order}: ${step.action.label} (${step.parameters})';
      AppLogger.info('Automation Step Starting: $stepLog');

      try {
        final success = await _executeSingleStep(step);
        if (success) {
          executedCount++;
          logs.add('✓ $stepLog - BAŞARILI');
        } else {
          failedCount++;
          logs.add('✗ $stepLog - BAŞARISIZ');

          if (!step.continueOnError) {
            AppLogger.info('Automation Execution Aborted: Step failed and continueOnError=false');
            logs.add('Otomasyon zinciri hata nedeniyle durduruldu.');
            stopwatch.stop();
            return AutomationResult.failure(
              executedSteps: executedCount,
              failedSteps: failedCount,
              executionTime: stopwatch.elapsed,
              status: 'ABORTED_ON_ERROR',
              logs: logs,
            );
          }
        }
      } catch (e) {
        failedCount++;
        logs.add('✗ $stepLog - HATA: $e');

        if (!step.continueOnError) {
          stopwatch.stop();
          return AutomationResult.failure(
            executedSteps: executedCount,
            failedSteps: failedCount,
            executionTime: stopwatch.elapsed,
            status: 'EXCEPTION_ABORT',
            logs: logs,
          );
        }
      }
    }

    stopwatch.stop();

    if (failedCount > 0) {
      return AutomationResult.failure(
        executedSteps: executedCount,
        failedSteps: failedCount,
        executionTime: stopwatch.elapsed,
        status: 'PARTIAL_FAILURE',
        logs: logs,
      );
    }

    return AutomationResult.successful(
      executedSteps: executedCount,
      executionTime: stopwatch.elapsed,
      logs: logs,
    );
  }

  Future<bool> _executeSingleStep(AutomationStepEntity step) async {
    final params = step.parameters;
    final commandText = params['command'] as String? ?? params['appName'] as String? ?? step.action.label;

    switch (step.action) {
      case AutomationActionType.delay:
        final durationMs = params['durationMs'] as int? ?? 1000;
        await Future.delayed(Duration(milliseconds: durationMs));
        return true;

      case AutomationActionType.speak:
        AppLogger.info('Automation Speak Step: "${params['message'] ?? commandText}"');
        return true;

      case AutomationActionType.appOpen:
      case AutomationActionType.call:
      case AutomationActionType.sendSMS:
      case AutomationActionType.flashlight:
      case AutomationActionType.mediaVolume:
      case AutomationActionType.openBrowser:
      case AutomationActionType.alarmCreate:
      case AutomationActionType.calendarCreate:
      case AutomationActionType.notificationRead:
      case AutomationActionType.fileOpen:
      default:
        final result = await actionEngineService.executeAction(
          CommandAnalysisResult(
            intentCode: 'AUTOMATION_STEP',
            intentLabel: step.action.label,
            commandName: step.action.name,
            confidence: 1.0,
            originalText: commandText,
            normalizedText: commandText.toLowerCase(),
            parameters: params,
            executionTime: Duration.zero,
          ),
        );
        return result.success;
    }
  }
}
