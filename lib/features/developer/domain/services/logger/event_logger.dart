import 'dart:async';
import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/core/utils/logger/app_logger.dart';
import 'package:jarvis/features/developer/data/models/developer_log_entry.dart';
import 'package:jarvis/features/developer/data/repository/developer_log_repository.dart';
import 'i_event_logger.dart';

class EventLogger implements IEventLogger {
  final DeveloperLogRepository _repository;
  final EventBus _eventBus;
  StreamSubscription<JarvisEvent>? _busSubscription;

  EventLogger(this._repository, this._eventBus) {
    _startListening();
  }

  void _startListening() {
    _busSubscription = _eventBus.stream.listen((event) {
      final level = _determineLogLevel(event.eventType);
      final isSuccess = event.eventType != JarvisEventType.errorOccurred &&
          event.eventType != JarvisEventType.serviceError &&
          event.eventType != JarvisEventType.wakeWordError &&
          event.eventType != JarvisEventType.capabilityFailed &&
          event.eventType != JarvisEventType.shareFailed &&
          event.eventType != JarvisEventType.chatOpenFailed &&
          event.eventType != JarvisEventType.channelOpenFailed &&
          event.eventType != JarvisEventType.workflowFailed &&
          event.eventType != JarvisEventType.stepFailed &&
          event.eventType != JarvisEventType.intentFailed;

      final entry = DeveloperLogEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        timestamp: DateTime.now(),
        module: event.sourceEngine,
        level: level,
        message: '${event.eventType.label} (${event.eventType.code})',
        payload: event.payload,
        isSuccess: isSuccess,
      );

      log(entry);
    });
  }

  LogLevel _determineLogLevel(JarvisEventType type) {
    switch (type) {
      case JarvisEventType.errorOccurred:
      case JarvisEventType.serviceError:
      case JarvisEventType.wakeWordError:
      case JarvisEventType.capabilityFailed:
      case JarvisEventType.shareFailed:
      case JarvisEventType.chatOpenFailed:
      case JarvisEventType.channelOpenFailed:
      case JarvisEventType.workflowFailed:
      case JarvisEventType.stepFailed:
      case JarvisEventType.intentFailed:
        return LogLevel.error;
      case JarvisEventType.permissionDenied:
      case JarvisEventType.permissionPermanentlyDenied:
      case JarvisEventType.workflowHalted:
      case JarvisEventType.nlpLowConfidence:
      case JarvisEventType.intentFallback:
        return LogLevel.warning;
      default:
        return LogLevel.info;
    }
  }

  @override
  void log(DeveloperLogEntry entry) {
    _repository.addLog(entry);
    AppLogger.info('EventLogger captured: [${entry.level.name.toUpperCase()}] ${entry.module} - ${entry.message}');
  }

  @override
  List<DeveloperLogEntry> getLogs() {
    return _repository.getAllLogs();
  }

  @override
  List<DeveloperLogEntry> getFilteredLogs({
    String? module,
    LogLevel? level,
    bool? isSuccess,
    DateTime? startDate,
    DateTime? endDate,
    String? searchQuery,
  }) {
    return _repository.getFilteredLogs(
      module: module,
      level: level,
      isSuccess: isSuccess,
      startDate: startDate,
      endDate: endDate,
      searchQuery: searchQuery,
    );
  }

  @override
  void clearLogs() {
    _repository.clearLogs();
  }

  @override
  Stream<DeveloperLogEntry> get onLogAdded => _repository.onLogAdded;

  void dispose() {
    _busSubscription?.cancel();
    _repository.dispose();
  }
}
