import '../models/performance_metrics_model.dart';

abstract class IPerformanceRepository {
  Future<void> saveSnapshot(PerformanceMetricsModel snapshot);
  Future<PerformanceMetricsModel> getLatestSnapshot();
  Future<List<PerformanceMetricsModel>> getHistory();
  Future<void> clearHistory();
}
