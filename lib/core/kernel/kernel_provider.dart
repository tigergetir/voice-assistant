import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/action/presentation/controllers/action_controller.dart';
import '../../features/action/services/action_engine.dart';
import '../../features/background/presentation/controllers/background_service_controller.dart';
import '../../features/background/services/background_engine.dart';
import '../../features/capability/presentation/controllers/capability_controller.dart';
import '../../features/command/presentation/controllers/command_controller.dart';
import '../../features/command/services/command_engine.dart';
import '../../features/permission/presentation/controllers/permission_controller.dart';
import '../../features/response/presentation/controllers/response_controller.dart';
import '../../features/response/services/response_engine.dart';
import '../../features/voice/presentation/controllers/voice_controller.dart';
import '../../features/voice/services/voice_engine.dart';
import '../../features/wake_word/presentation/controllers/wake_word_controller.dart';
import '../../features/contact/presentation/controllers/contact_controller.dart';
import '../../features/phone/presentation/controllers/phone_controller.dart';
import '../../features/sms/presentation/controllers/sms_controller.dart';
import '../../features/notification/presentation/controllers/notification_controller.dart';
import '../../features/alarm/presentation/controllers/alarm_controller.dart';
import '../../features/calendar/presentation/controllers/calendar_controller.dart';
import '../../features/media/presentation/controllers/media_controller.dart';
import '../../features/file_system/presentation/controllers/file_controller.dart';
import '../../features/device_control/presentation/controllers/device_control_controller.dart';
import '../../features/automation/presentation/controllers/automation_controller.dart';
import '../../features/app_integration/presentation/controllers/app_integration_controller.dart';
import '../../features/intent_engine/presentation/controllers/intent_controller.dart';
import '../../features/integrations/media/presentation/controllers/media_integration_controller.dart';
import '../../features/workflow/presentation/controllers/workflow_controller.dart';
import '../../features/nlp/presentation/controllers/nlp_controller.dart';
import '../../features/voice_experience/presentation/controllers/voice_experience_controller.dart';
import '../../features/security/presentation/controllers/security_controller.dart';
import '../../features/performance/presentation/controllers/performance_optimization_controller.dart';
import '../../features/developer/presentation/controllers/developer_controller.dart';
import '../diagnostics/diagnostics_service.dart';
import 'application_kernel.dart';

final applicationKernelProvider = Provider<ApplicationKernel>((ref) {
  final kernel = ApplicationKernel();

  if (!kernel.isInitialized) {
    final voiceService = ref.watch(voiceServiceProvider);
    final commandService = ref.watch(commandEngineServiceProvider);
    final responseService = ref.watch(responseEngineServiceProvider);
    final actionService = ref.watch(actionEngineServiceProvider);
    final backgroundService = ref.watch(jarvisBackgroundServiceProvider);
    final wakeWordEngine = ref.watch(wakeWordEngineProvider);
    final permissionEngine = ref.watch(permissionEngineProvider);
    final capabilityEngine = ref.watch(capabilityEngineProvider);
    final contactEngine = ref.watch(contactEngineProvider);
    final phoneEngine = ref.watch(phoneEngineProvider);
    final smsEngine = ref.watch(smsEngineProvider);
    final notificationEngine = ref.watch(notificationEngineProvider);
    final alarmEngine = ref.watch(alarmEngineProvider);
    final calendarEngine = ref.watch(calendarEngineProvider);
    final mediaEngine = ref.watch(mediaEngineProvider);
    final fileEngine = ref.watch(fileEngineProvider);
    final deviceControlEngine = ref.watch(deviceControlEngineProvider);
    final automationEngine = ref.watch(automationEngineProvider);
    final appIntegrationEngine = ref.watch(appIntegrationEngineProvider);
    final intentEngine = ref.watch(intentEngineProvider);
    final mediaIntegrationEngine = ref.watch(mediaIntegrationEngineProvider);
    final workflowEngine = ref.watch(workflowEngineProvider);
    final nlpEngine = ref.watch(nlpEngineProvider);
    final developerEngine = ref.watch(developerEngineProvider);
    final voiceExperienceEngine = ref.watch(voiceExperienceEngineProvider);
    final securityEngine = ref.watch(securityEngineProvider);
    final performanceEngine = ref.watch(performanceOptimizationEngineProvider);

    kernel.registerEngine(VoiceEngine(voiceService));
    kernel.registerEngine(CommandEngine(commandService));
    kernel.registerEngine(ResponseEngine(responseService));
    kernel.registerEngine(ActionEngine(actionService));
    kernel.registerEngine(BackgroundEngine(backgroundService));
    kernel.registerEngine(wakeWordEngine);
    kernel.registerEngine(permissionEngine);
    kernel.registerEngine(capabilityEngine);
    kernel.registerEngine(contactEngine);
    kernel.registerEngine(phoneEngine);
    kernel.registerEngine(smsEngine);
    kernel.registerEngine(notificationEngine);
    kernel.registerEngine(alarmEngine);
    kernel.registerEngine(calendarEngine);
    kernel.registerEngine(mediaEngine);
    kernel.registerEngine(fileEngine);
    kernel.registerEngine(deviceControlEngine);
    kernel.registerEngine(automationEngine);
    kernel.registerEngine(appIntegrationEngine);
    kernel.registerEngine(intentEngine);
    kernel.registerEngine(mediaIntegrationEngine);
    kernel.registerEngine(workflowEngine);
    kernel.registerEngine(nlpEngine);
    kernel.registerEngine(developerEngine);
    kernel.registerEngine(voiceExperienceEngine);
    kernel.registerEngine(securityEngine);
    kernel.registerEngine(performanceEngine);

    kernel.boot();
  }

  return kernel;
});

final diagnosticsServiceProvider = Provider<DiagnosticsService>((ref) {
  final kernel = ref.watch(applicationKernelProvider);
  return DiagnosticsService(kernel);
});
