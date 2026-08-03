import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../permission/presentation/controllers/permission_controller.dart';
import '../../data/repository/device_control_repository_impl.dart';
import '../../domain/entities/device_control_result.dart';
import '../../domain/platform/device_control_platform_service.dart';
import '../../domain/repository/device_control_repository.dart';
import '../../domain/services/device_control_engine.dart';
import '../../domain/services/device_control_engine_service.dart';
import 'device_control_state.dart';

final deviceControlRepositoryProvider = Provider<DeviceControlRepository>((ref) {
  return DeviceControlRepositoryImpl();
});

final deviceControlPlatformServiceProvider = Provider<DeviceControlPlatformService>((ref) {
  return DeviceControlPlatformServiceImpl();
});

final deviceControlEngineServiceProvider = Provider<DeviceControlEngineService>((ref) {
  final repository = ref.watch(deviceControlRepositoryProvider);
  final platformService = ref.watch(deviceControlPlatformServiceProvider);
  final permissionEngine = ref.watch(permissionEngineProvider);

  final service = DeviceControlEngineService(
    repository: repository,
    platformService: platformService,
    permissionEngine: permissionEngine,
  );
  service.init();
  ref.onDispose(() => service.dispose());
  return service;
});

final deviceControlEngineProvider = Provider<DeviceControlEngine>((ref) {
  final service = ref.watch(deviceControlEngineServiceProvider);
  return DeviceControlEngine(service);
});

class DeviceControlController extends StateNotifier<DeviceControlState> {
  final DeviceControlEngineService _service;

  DeviceControlController(this._service) : super(const DeviceControlState()) {
    refresh();
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true);
    final deviceState = await _service.getCurrentDeviceState();

    state = state.copyWith(
      deviceState: deviceState,
      isLoading: false,
    );
  }

  Future<DeviceControlResult> processDeviceCommand(String commandText) async {
    state = state.copyWith(isLoading: true, lastQuery: commandText);
    final result = await _service.processDeviceCommand(commandText);
    await refresh();

    state = state.copyWith(
      isLoading: false,
      lastResult: result,
    );

    return result;
  }
}

final deviceControlControllerProvider =
    StateNotifierProvider<DeviceControlController, DeviceControlState>((ref) {
  final service = ref.watch(deviceControlEngineServiceProvider);
  return DeviceControlController(service);
});
