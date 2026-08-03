import '../domain/models/performance_metrics_model.dart';
import '../domain/repositories/performance_repository_interface.dart';

class PerformanceRepository implements IPerformanceRepository {
  final List<PerformanceMetricsModel> _history = [];
  static const int _maxCapacity = 100;

  @override
  Future<void> saveSnapshot(PerformanceMetricsModel snapshot) async {
    if (_history.length >= _maxCapacity) {
      _history.removeAt(0);
    }
    _history.add(snapshot);
  }

  @override
  Future<PerformanceMetricsModel> getLatestSnapshot() async {
    if (_history.isEmpty) {
      return PerformanceMetricsModel.initial();
    }
    return _history.last;
  }

  @override
  Future<List<PerformanceMetricsModel>> getHistory() async {
    return List.unmodifiable(_history);
  }

  @override
  Future<void> clearHistory() async {
    _history.clear();
  }
}
