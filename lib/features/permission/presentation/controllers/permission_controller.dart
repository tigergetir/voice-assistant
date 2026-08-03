import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/kernel/application_kernel.dart';
import '../../models/jarvis_permission.dart';
import '../../models/jarvis_permission_status.dart';
import '../../models/permission_state_model.dart';
import '../../services/permission_engine.dart';

final permissionEngineProvider = Provider<PermissionEngine>((ref) {
  final eventBus = ApplicationKernel().eventBus;
  final engine = PermissionEngine(eventBus: eventBus);
  engine.initialize();
  return engine;
});

final permissionControllerProvider =
    StateNotifierProvider<PermissionController, PermissionStateModel>((ref) {
  return PermissionController(ref.watch(permissionEngineProvider));
});

class PermissionController extends StateNotifier<PermissionStateModel> {
  final PermissionEngine _engine;

  PermissionController(this._engine) : super(const PermissionStateModel()) {
    checkAllPermissions();
  }

  Future<void> checkAllPermissions() async {
    state = state.copyWith(isProcessing: true);
    final results = await _engine.checkAllPermissions();
    state = state.copyWith(
      permissions: results,
      isProcessing: false,
    );
  }

  Future<void> requestPermission(JarvisPermission permission) async {
    state = state.copyWith(isProcessing: true);
    final status = await _engine.requestPermission(permission);
    final updated = Map<JarvisPermission, JarvisPermissionStatus>.from(state.permissions);
    updated[permission] = status;
    state = state.copyWith(
      permissions: updated,
      isProcessing: false,
    );
  }

  Future<void> requestMultiplePermissions(List<JarvisPermission> permissions) async {
    state = state.copyWith(isProcessing: true);
    final results = await _engine.requestMultiplePermissions(permissions);
    final updated = Map<JarvisPermission, JarvisPermissionStatus>.from(state.permissions);
    updated.addAll(results);
    state = state.copyWith(
      permissions: updated,
      isProcessing: false,
    );
  }

  Future<void> openAppSettings(JarvisPermission permission) async {
    await _engine.openSettings(permission);
  }
}
