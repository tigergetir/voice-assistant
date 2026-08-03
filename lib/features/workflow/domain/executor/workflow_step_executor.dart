import 'package:jarvis/core/utils/logger/app_logger.dart';
import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import '../entities/workflow_action_type.dart';
import '../models/workflow_step.dart';

class StepExecutionResult {
  final bool success;
  final String stepName;
  final String? error;

  StepExecutionResult({
    required this.success,
    required this.stepName,
    this.error,
  });
}

class WorkflowStepExecutor {
  final PlatformIntentLauncher _launcher;

  WorkflowStepExecutor([PlatformIntentLauncher? launcher])
      : _launcher = launcher ?? const PlatformIntentLauncher();

  Future<StepExecutionResult> executeStep(WorkflowStep step) async {
    final stepName = 'Step ${step.order}: ${step.actionType.label} (${step.target})';
    AppLogger.info('Executing workflow step: $stepName');

    try {
      switch (step.actionType) {
        case WorkflowActionType.launchApp:
          final success = await _launcher.launchAppPackage(step.target);
          return StepExecutionResult(
            success: success,
            stepName: stepName,
            error: success ? null : 'Uygulama başlatılamadı: ${step.target}',
          );

        case WorkflowActionType.openDeepLink:
        case WorkflowActionType.openBrowser:
          final success = await _launcher.launchUri(step.target);
          return StepExecutionResult(
            success: success,
            stepName: stepName,
            error: success ? null : 'Link açılamadı: ${step.target}',
          );

        case WorkflowActionType.navigation:
          final uri = 'google.navigation:q=${Uri.encodeComponent(step.target)}';
          final fallback = 'https://www.google.com/maps/search/${Uri.encodeComponent(step.target)}';
          final success = await _launcher.launchUri(uri, fallbackUrl: fallback);
          return StepExecutionResult(
            success: success,
            stepName: stepName,
            error: success ? null : 'Navigasyon başlatılamadı.',
          );

        case WorkflowActionType.openSettings:
          final uri = 'android.settings.${step.target.toUpperCase()}_SETTINGS';
          final success = await _launcher.launchUri(uri);
          return StepExecutionResult(
            success: success,
            stepName: stepName,
            error: success ? null : 'Ayarlar açılamadı.',
          );

        case WorkflowActionType.delay:
          final seconds = step.parameters['seconds'] as int? ?? 1;
          await Future.delayed(Duration(seconds: seconds));
          return StepExecutionResult(success: true, stepName: stepName);

        case WorkflowActionType.speak:
          AppLogger.info('Workflow spoken text: ${step.target}');
          return StepExecutionResult(success: true, stepName: stepName);

        default:
          AppLogger.info('Simulated workflow step execution for: ${step.actionType.code}');
          return StepExecutionResult(success: true, stepName: stepName);
      }
    } catch (e) {
      return StepExecutionResult(
        success: false,
        stepName: stepName,
        error: e.toString(),
      );
    }
  }
}
