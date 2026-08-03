import 'dart:async';
import 'package:jarvis/features/developer/data/models/developer_log_entry.dart';

class DeveloperLogRepository {
  final int maxCapacity;
  final List<DeveloperLogEntry> _logs = [];
  final StreamController<DeveloperLogEntry> _logStreamController =
      StreamController<DeveloperLogEntry>.broadcast();

  DeveloperLogRepository({this.maxCapacity = 1000});

  Stream<DeveloperLogEntry> get onLogAdded => _logStreamController.stream;

  void addLog(DeveloperLogEntry entry) {
    if (_logs.length >= maxCapacity) {
      _logs.removeAt(0); // Maintain circular buffer capacity
    }
    _logs.add(entry);
    if (!_logStreamController.isClosed) {
      _logStreamController.add(entry);
    }
  }

  List<DeveloperLogEntry> getAllLogs() {
    return List.unmodifiable(_logs);
  }

  List<DeveloperLogEntry> getFilteredLogs({
    String? module,
    LogLevel? level,
    bool? isSuccess,
    DateTime? startDate,
    DateTime? endDate,
    String? searchQuery,
  }) {
    return _logs.where((log) {
      if (module != null && module.isNotEmpty && log.module.toLowerCase() != module.toLowerCase()) {
        return false;
      }
      if (level != null && log.level != level) {
        return false;
      }
      if (isSuccess != null && log.isSuccess != isSuccess) {
        return false;
      }
      if (startDate != null && log.timestamp.isBefore(startDate)) {
        return false;
      }
      if (endDate != null && log.timestamp.isAfter(endDate)) {
        return false;
      }
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final query = searchQuery.toLowerCase().trim();
        final matchesMsg = log.message.toLowerCase().contains(query);
        final matchesMod = log.module.toLowerCase().contains(query);
        if (!matchesMsg && !matchesMod) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  void clearLogs() {
    _logs.clear();
  }

  void dispose() {
    if (!_logStreamController.isClosed) {
      _logStreamController.close();
    }
  }
}
