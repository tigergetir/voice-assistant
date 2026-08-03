import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/kernel/application_kernel.dart';
import '../../models/background_service_model.dart';
import '../../models/background_service_state.dart';
import '../../services/battery_optimization_service.dart';
import '../../services/jarvis_background_service.dart';

final batteryOptimizationServiceProvider = Provider<BatteryOptimizationService>((ref) {
  final service = BatteryOptimizationService();
  service.init();
  return service;
});

final jarvisBackgroundServiceProvider = Provider<JarvisBackgroundService>((ref) {
  final service = JarvisBackgroundService(ApplicationKernel().eventBus);
  service.init();
  return service;
});

final backgroundServiceControllerProvider =
    StateNotifierProvider<BackgroundServiceController, BackgroundServiceModel>((ref) {
  return BackgroundServiceController(
    ref.watch(jarvisBackgroundServiceProvider),
    ref.watch(batteryOptimizationServiceProvider),
  );
});

class BackgroundServiceController extends StateNotifier<BackgroundServiceModel> {
  final JarvisBackgroundService _backgroundService;
  final BatteryOptimizationService _batteryService;

  BackgroundServiceController(
    this._backgroundService,
    this._batteryService,
  ) : super(const BackgroundServiceModel()) {
    checkStatus();
  }

  Future<void> checkStatus() async {
    final running = await _backgroundService.isServiceRunning();
    final batteryIgnored = await _batteryService.isBatteryOptimizationIgnored();

    state = state.copyWith(
      isRunning: running,
      status: running ? BackgroundServiceState.running : BackgroundServiceState.stopped,
      batteryOptimizationIgnored: batteryIgnored,
      startedAt: running ? (state.startedAt ?? DateTime.now()) : null,
    );
  }

  Future<void> startService() async {
    state = state.copyWith(status: BackgroundServiceState.starting);
    final ok = await _backgroundService.startService();
    if (ok) {
      state = state.copyWith(
        isRunning: true,
        status: BackgroundServiceState.running,
        startedAt: DateTime.now(),
        errorMessage: null,
      );
    } else {
      state = state.copyWith(
        isRunning: false,
        status: BackgroundServiceState.error,
        errorMessage: 'Arka plan servisi başlatılamadı.',
      );
    }
  }

  Future<void> stopService() async {
    await _backgroundService.stopService();
    state = state.copyWith(
      isRunning: false,
      status: BackgroundServiceState.stopped,
      startedAt: null,
    );
  }

  Future<void> requestBatteryOptimizationIgnore() async {
    final granted = await _batteryService.requestIgnoreBatteryOptimization();
    state = state.copyWith(batteryOptimizationIgnored: granted);
  }
}
