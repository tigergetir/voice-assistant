import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../action/presentation/controllers/action_controller.dart';
import '../../data/repository/automation_repository_impl.dart';
import '../../domain/entities/automation_result.dart';
import '../../domain/executor/automation_executor.dart';
import '../../domain/repository/automation_repository.dart';
import '../../domain/services/automation_engine.dart';
import '../../domain/services/automation_engine_service.dart';
import 'automation_state.dart';

final automationRepositoryProvider = Provider<AutomationRepository>((ref) {
  return AutomationRepositoryImpl();
});

final automationExecutorProvider = Provider<AutomationExecutor>((ref) {
  final actionService = ref.watch(actionEngineServiceProvider);
  return AutomationExecutor(actionEngineService: actionService);
});

final automationEngineServiceProvider = Provider<AutomationEngineService>((ref) {
  final repository = ref.watch(automationRepositoryProvider);
  final executor = ref.watch(automationExecutorProvider);
  final actionService = ref.watch(actionEngineServiceProvider);

  final service = AutomationEngineService(
    repository: repository,
    executor: executor,
  );
  service.init();
  actionService.registerAutomationEngineService(service);
  ref.onDispose(() => service.dispose());
  return service;
});

final automationEngineProvider = Provider<AutomationEngine>((ref) {
  final service = ref.watch(automationEngineServiceProvider);
  return AutomationEngine(service);
});

class AutomationController extends StateNotifier<AutomationState> {
  final AutomationEngineService _service;

  AutomationController(this._service) : super(const AutomationState()) {
    refresh();
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true);
    final list = await _service.getAllAutomations();

    state = state.copyWith(
      automations: list,
      isLoading: false,
    );
  }

  Future<AutomationResult> processAutomationCommand(String commandText) async {
    state = state.copyWith(isLoading: true, lastQuery: commandText);
    final result = await _service.processAutomationCommand(commandText);
    await refresh();

    state = state.copyWith(
      isLoading: false,
      lastResult: result,
    );

    return result;
  }
}

final automationControllerProvider =
    StateNotifierProvider<AutomationController, AutomationState>((ref) {
  final service = ref.watch(automationEngineServiceProvider);
  return AutomationController(service);
});
