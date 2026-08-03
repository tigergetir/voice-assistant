import 'package:jarvis/features/developer/data/models/developer_log_entry.dart';

abstract class IEventLogger {
  void log(DeveloperLogEntry entry);
  List<DeveloperLogEntry> getLogs();
  List<DeveloperLogEntry> getFilteredLogs({
    String? module,
    LogLevel? level,
    bool? isSuccess,
    DateTime? startDate,
    DateTime? endDate,
    String? searchQuery,
  });
  void clearLogs();
  Stream<DeveloperLogEntry> get onLogAdded;
}
