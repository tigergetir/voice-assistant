import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../permission/presentation/controllers/permission_controller.dart';
import '../../data/repository/alarm_repository_impl.dart';
import '../../domain/entities/alarm_result.dart';
import '../../domain/platform/alarm_platform_service.dart';
import '../../domain/repository/alarm_repository.dart';
import '../../domain/services/alarm_engine.dart';
import '../../domain/services/alarm_engine_service.dart';
import 'alarm_state.dart';

final alarmRepositoryProvider = Provider<AlarmRepository>((ref) {
  return AlarmRepositoryImpl();
});

final alarmPlatformServiceProvider = Provider<AlarmPlatformService>((ref) {
  return AlarmPlatformServiceImpl();
});

final alarmEngineServiceProvider = Provider<AlarmEngineService>((ref) {
  final repository = ref.watch(alarmRepositoryProvider);
  final platformService = ref.watch(alarmPlatformServiceProvider);
  final permissionEngine = ref.watch(permissionEngineProvider);

  final service = AlarmEngineService(
    repository: repository,
    platformService: platformService,
    permissionEngine: permissionEngine,
  );
  service.init();
  ref.onDispose(() => service.dispose());
  return service;
});

final alarmEngineProvider = Provider<AlarmEngine>((ref) {
  final service = ref.watch(alarmEngineServiceProvider);
  return AlarmEngine(service);
});

class AlarmController extends StateNotifier<AlarmState> {
  final AlarmEngineService _service;

  AlarmController(this._service) : super(const AlarmState()) {
    refresh();
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true);
    final alarms = await _service.getAllAlarms();
    final latest = await _service.getLatestAlarm();
    final activeCount = await _service.getActiveCount();

    state = state.copyWith(
      alarms: alarms,
      latestAlarm: latest,
      totalCount: alarms.length,
      activeCount: activeCount,
      isLoading: false,
    );
  }

  Future<AlarmResult> processAlarmCommand(String commandText) async {
    state = state.copyWith(isLoading: true, lastQuery: commandText);
    final result = await _service.processAlarmCommand(commandText);
    await refresh();

    state = state.copyWith(
      isLoading: false,
      lastResult: result,
    );

    return result;
  }

  Future<void> toggleAlarm(String id, bool enabled) async {
    await _service.toggleAlarm(id, enabled);
    await refresh();
  }
}

final alarmControllerProvider =
    StateNotifierProvider<AlarmController, AlarmState>((ref) {
  final service = ref.watch(alarmEngineServiceProvider);
  return AlarmController(service);
});
