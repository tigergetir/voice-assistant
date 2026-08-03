import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../command/entities/command_analysis_result.dart';
import '../../../alarm/presentation/controllers/alarm_controller.dart';
import '../../../automation/presentation/controllers/automation_controller.dart';
import '../../../calendar/presentation/controllers/calendar_controller.dart';
import '../../../device_control/presentation/controllers/device_control_controller.dart';
import '../../../file_system/presentation/controllers/file_controller.dart';
import '../../../media/presentation/controllers/media_controller.dart';
import '../../../notification/presentation/controllers/notification_controller.dart';
import '../../../phone/presentation/controllers/phone_controller.dart';
import '../../../sms/presentation/controllers/sms_controller.dart';
import '../../entities/action_result_entity.dart';
import '../../services/action_engine_service.dart';
import '../../services/app_launcher_service.dart';

final appLauncherServiceProvider = Provider<AppLauncherService>((ref) {
  final service = AppLauncherService();
  service.init();
  return service;
});

final actionEngineServiceProvider = Provider<ActionEngineService>((ref) {
  final launcher = ref.watch(appLauncherServiceProvider);
  final phoneEngineService = ref.watch(phoneEngineServiceProvider);
  final smsEngineService = ref.watch(smsEngineServiceProvider);
  final notificationEngineService = ref.watch(notificationEngineServiceProvider);
  final alarmEngineService = ref.watch(alarmEngineServiceProvider);
  final calendarEngineService = ref.watch(calendarEngineServiceProvider);
  final mediaEngineService = ref.watch(mediaEngineServiceProvider);
  final fileEngineService = ref.watch(fileEngineServiceProvider);
  final deviceControlEngineService = ref.watch(deviceControlEngineServiceProvider);
  final service = ActionEngineService(
    launcher,
    phoneEngineService,
    smsEngineService,
    notificationEngineService,
    alarmEngineService,
    calendarEngineService,
    mediaEngineService,
    fileEngineService,
    deviceControlEngineService,
  );
  service.init();
  return service;
});

final actionControllerProvider =
    StateNotifierProvider<ActionController, ActionResultEntity?>((ref) {
  return ActionController(ref.watch(actionEngineServiceProvider));
});

class ActionController extends StateNotifier<ActionResultEntity?> {
  final ActionEngineService _engineService;

  ActionController(this._engineService) : super(null);

  Future<ActionResultEntity> executeAction(CommandAnalysisResult commandResult) async {
    final result = await _engineService.executeAction(commandResult);
    state = result;
    return result;
  }

  void reset() {
    state = null;
  }
}
