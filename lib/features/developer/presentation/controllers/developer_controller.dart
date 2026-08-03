import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/core/kernel/kernel_provider.dart';
import 'package:jarvis/features/developer/data/models/developer_log_entry.dart';
import 'package:jarvis/features/developer/data/models/engine_health_model.dart';
import 'package:jarvis/features/developer/data/models/performance_snapshot_model.dart';
import '../../domain/services/developer_engine.dart';
import '../../domain/services/developer_engine_service.dart';
import '../../domain/services/export/log_exporter_service.dart';

class DeveloperState {
  final List<DeveloperLogEntry> logs;
  final List<EngineHealthModel> healthCheckList;
  final PerformanceSnapshotModel? performanceSnapshot;
  final String? selectedModuleFilter;
  final LogLevel? selectedLevelFilter;
  final String searchQuery;

  const DeveloperState({
    this.logs = const [],
    this.healthCheckList = const [],
    this.performanceSnapshot,
    this.selectedModuleFilter,
    this.selectedLevelFilter,
    this.searchQuery = '',
  });

  DeveloperState copyWith({
    List<DeveloperLogEntry>? logs,
    List<EngineHealthModel>? healthCheckList,
    PerformanceSnapshotModel? performanceSnapshot,
    String? selectedModuleFilter,
    LogLevel? selectedLevelFilter,
    String? searchQuery,
  }) {
    return DeveloperState(
      logs: logs ?? this.logs,
      healthCheckList: healthCheckList ?? this.healthCheckList,
      performanceSnapshot: performanceSnapshot ?? this.performanceSnapshot,
      selectedModuleFilter: selectedModuleFilter ?? this.selectedModuleFilter,
      selectedLevelFilter: selectedLevelFilter ?? this.selectedLevelFilter,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class DeveloperController extends StateNotifier<DeveloperState> {
  final DeveloperEngineService _service;
  StreamSubscription<DeveloperLogEntry>? _logSub;

  DeveloperController(this._service) : super(const DeveloperState()) {
    _init();
  }

  void _init() {
    refreshData();
    _logSub = _service.logger.onLogAdded.listen((_) {
      _updateLogs();
    });
  }

  void refreshData() {
    final health = _service.runHealthChecks();
    final perf = _service.getPerformanceSnapshot();
    state = state.copyWith(
      healthCheckList: health,
      performanceSnapshot: perf,
    );
    _updateLogs();
  }

  void _updateLogs() {
    final filtered = _service.logger.getFilteredLogs(
      module: state.selectedModuleFilter,
      level: state.selectedLevelFilter,
      searchQuery: state.searchQuery,
    );
    state = state.copyWith(logs: filtered);
  }

  void setModuleFilter(String? module) {
    state = state.copyWith(selectedModuleFilter: module);
    _updateLogs();
  }

  void setLevelFilter(LogLevel? level) {
    state = state.copyWith(selectedLevelFilter: level);
    _updateLogs();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    _updateLogs();
  }

  void clearLogs() {
    _service.logger.clearLogs();
    _updateLogs();
  }

  String exportLogs(ExportFormat format) {
    return _service.exportLogs(state.logs, format);
  }

  @override
  void dispose() {
    _logSub?.cancel();
    super.dispose();
  }
}

final developerEngineServiceProvider = Provider<DeveloperEngineService>((ref) {
  final kernel = ApplicationKernel();
  return DeveloperEngineService(kernel.eventBus, kernel);
});

final developerEngineProvider = Provider<DeveloperEngine>((ref) {
  final service = ref.watch(developerEngineServiceProvider);
  return DeveloperEngine(service);
});

final developerControllerProvider = StateNotifierProvider<DeveloperController, DeveloperState>((ref) {
  final service = ref.watch(developerEngineServiceProvider);
  return DeveloperController(service);
});
