import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/kernel/application_kernel.dart';
import '../../domain/entities/app_info_entity.dart';
import '../../domain/entities/app_integration_action.dart';
import '../../domain/entities/app_integration_result.dart';
import '../../domain/registry/app_registry.dart';
import '../../domain/services/application_integration_engine.dart';
import '../../domain/services/application_integration_engine_service.dart';
import '../../domain/services/share_engine_service.dart';

final appRegistryProvider = Provider<AppRegistry>((ref) => AppRegistry());

final shareEngineServiceProvider = Provider<ShareEngineService>((ref) {
  final eventBus = ApplicationKernel().eventBus;
  return ShareEngineService(eventBus);
});

final appIntegrationEngineServiceProvider = Provider<AppIntegrationEngineService>((ref) {
  final registry = ref.watch(appRegistryProvider);
  final shareEngine = ref.watch(shareEngineServiceProvider);
  final eventBus = ApplicationKernel().eventBus;
  return AppIntegrationEngineService(registry, shareEngine, eventBus);
});

final appIntegrationEngineProvider = Provider<ApplicationIntegrationEngine>((ref) {
  final service = ref.watch(appIntegrationEngineServiceProvider);
  return ApplicationIntegrationEngine(service);
});

class AppIntegrationState {
  final int installedAppsCount;
  final int supportedIntegrationsCount;
  final String? lastOpenedAppName;
  final int failedIntegrationCount;
  final List<AppInfoEntity> installedApps;
  final bool isScanning;

  const AppIntegrationState({
    this.installedAppsCount = 22,
    this.supportedIntegrationsCount = 22,
    this.lastOpenedAppName,
    this.failedIntegrationCount = 0,
    this.installedApps = const [],
    this.isScanning = false,
  });

  AppIntegrationState copyWith({
    int? installedAppsCount,
    int? supportedIntegrationsCount,
    String? lastOpenedAppName,
    int? failedIntegrationCount,
    List<AppInfoEntity>? installedApps,
    bool? isScanning,
  }) {
    return AppIntegrationState(
      installedAppsCount: installedAppsCount ?? this.installedAppsCount,
      supportedIntegrationsCount: supportedIntegrationsCount ?? this.supportedIntegrationsCount,
      lastOpenedAppName: lastOpenedAppName ?? this.lastOpenedAppName,
      failedIntegrationCount: failedIntegrationCount ?? this.failedIntegrationCount,
      installedApps: installedApps ?? this.installedApps,
      isScanning: isScanning ?? this.isScanning,
    );
  }
}

class AppIntegrationController extends StateNotifier<AppIntegrationState> {
  final AppIntegrationEngineService _service;

  AppIntegrationController(this._service) : super(const AppIntegrationState()) {
    refreshState();
  }

  void refreshState() {
    state = state.copyWith(
      installedAppsCount: _service.registry.installedAppsCount,
      supportedIntegrationsCount: _service.registry.supportedIntegrationsCount,
      lastOpenedAppName: _service.lastOpenedAppName,
      failedIntegrationCount: _service.failedIntegrationCount,
      installedApps: _service.registry.registeredApps,
    );
  }

  Future<AppIntegrationResult> launchApp(String appQuery) async {
    final result = await _service.executeAppAction(appQuery, AppIntegrationAction.launchApp);
    refreshState();
    return result;
  }

  Future<AppIntegrationResult> executeAction(
    String appQuery,
    AppIntegrationAction action, [
    Map<String, dynamic> params = const {},
  ]) async {
    final result = await _service.executeAppAction(appQuery, action, params);
    refreshState();
    return result;
  }
}

final appIntegrationControllerProvider =
    StateNotifierProvider<AppIntegrationController, AppIntegrationState>((ref) {
  final service = ref.watch(appIntegrationEngineServiceProvider);
  return AppIntegrationController(service);
});
