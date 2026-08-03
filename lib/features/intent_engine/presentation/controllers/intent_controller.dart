import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/bus/event_bus.dart';
import '../../../app_integration/presentation/controllers/app_integration_controller.dart';
import '../../domain/entities/intent_result.dart';
import '../../domain/registry/deep_link_registry.dart';
import '../../domain/router/intent_router.dart';
import '../../domain/services/intent_engine.dart';
import '../../domain/services/intent_engine_service.dart';

class IntentState {
  final int totalIntents;
  final int successfulIntents;
  final int fallbackCount;
  final IntentResult? lastIntentResult;

  const IntentState({
    this.totalIntents = 0,
    this.successfulIntents = 0,
    this.fallbackCount = 0,
    this.lastIntentResult,
  });

  IntentState copyWith({
    int? totalIntents,
    int? successfulIntents,
    int? fallbackCount,
    IntentResult? lastIntentResult,
  }) {
    return IntentState(
      totalIntents: totalIntents ?? this.totalIntents,
      successfulIntents: successfulIntents ?? this.successfulIntents,
      fallbackCount: fallbackCount ?? this.fallbackCount,
      lastIntentResult: lastIntentResult ?? this.lastIntentResult,
    );
  }
}

class IntentController extends StateNotifier<IntentState> {
  final IntentEngineService _service;

  IntentController(this._service) : super(const IntentState()) {
    _updateState();
  }

  void _updateState() {
    state = IntentState(
      totalIntents: _service.totalIntents,
      successfulIntents: _service.successfulIntents,
      fallbackCount: _service.fallbackCount,
      lastIntentResult: _service.lastIntentResult,
    );
  }

  Future<IntentResult?> processCommand(String text) async {
    final result = await _service.processCommandText(text);
    _updateState();
    return result;
  }
}

final deepLinkRegistryProvider = Provider<DeepLinkRegistry>((ref) {
  return DeepLinkRegistry();
});

final intentRouterProvider = Provider<IntentRouter>((ref) {
  final deepLinkRegistry = ref.watch(deepLinkRegistryProvider);
  return IntentRouter(deepLinkRegistry);
});

final intentEngineServiceProvider = Provider<IntentEngineService>((ref) {
  final appRegistry = ref.watch(appRegistryProvider);
  final deepLinkRegistry = ref.watch(deepLinkRegistryProvider);
  final router = ref.watch(intentRouterProvider);
  final eventBus = EventBus();
  return IntentEngineService(appRegistry, deepLinkRegistry, router, eventBus);
});

final intentEngineProvider = Provider<IntentEngine>((ref) {
  final service = ref.watch(intentEngineServiceProvider);
  return IntentEngine(service);
});

final intentControllerProvider = StateNotifierProvider<IntentController, IntentState>((ref) {
  final service = ref.watch(intentEngineServiceProvider);
  return IntentController(service);
});
