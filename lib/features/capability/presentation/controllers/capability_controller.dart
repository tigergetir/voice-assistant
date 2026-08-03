import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/kernel/application_kernel.dart';
import '../../models/capability_model.dart';
import '../../models/capability_result_model.dart';
import '../../models/capability_state_model.dart';
import '../../services/capability_engine.dart';

final capabilityEngineProvider = Provider<CapabilityEngine>((ref) {
  final eventBus = ApplicationKernel().eventBus;
  final engine = CapabilityEngine(eventBus: eventBus);
  engine.initialize();
  return engine;
});

final capabilityControllerProvider =
    StateNotifierProvider<CapabilityController, CapabilityStateModel>((ref) {
  return CapabilityController(ref.watch(capabilityEngineProvider));
});

class CapabilityController extends StateNotifier<CapabilityStateModel> {
  final CapabilityEngine _engine;

  CapabilityController(this._engine) : super(const CapabilityStateModel()) {
    discoverCapabilities();
  }

  Future<void> discoverCapabilities() async {
    state = state.copyWith(isProcessing: true);
    final statusMap = await _engine.discoverCapabilities();

    final modelMap = <String, CapabilityModel>{};
    for (final cap in _engine.getCapabilities()) {
      modelMap[cap.id] = cap;
    }

    state = state.copyWith(
      capabilities: modelMap,
      statusMap: statusMap,
      isProcessing: false,
    );
  }

  void toggleCapability(String id, bool enable) {
    if (enable) {
      _engine.enableCapability(id);
    } else {
      _engine.disableCapability(id);
    }
    discoverCapabilities();
  }

  Future<CapabilityResultModel> executeCapability(
    String id,
    Map<String, dynamic> params,
  ) async {
    state = state.copyWith(isProcessing: true);
    final result = await _engine.executeCapability(id, params);
    state = state.copyWith(
      lastResult: result,
      isProcessing: false,
    );
    return result;
  }
}
