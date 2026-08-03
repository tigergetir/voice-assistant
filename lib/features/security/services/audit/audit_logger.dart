import '../../../../core/bus/event_bus.dart';
import '../../../../core/events/jarvis_event.dart';
import '../../../../core/events/jarvis_event_type.dart';
import '../../domain/models/security_audit_entry.dart';
import '../../domain/repositories/security_repository_interface.dart';

class AuditLogger {
  final ISecurityRepository _repository;
  final EventBus? _eventBus;

  AuditLogger({
    required ISecurityRepository repository,
    EventBus? eventBus,
  })  : _repository = repository,
        _eventBus = eventBus;

  Future<void> logEvent({
    required String eventType,
    required String description,
    AuditSeverity severity = AuditSeverity.info,
    Map<String, dynamic> metadata = const {},
  }) async {
    final entry = SecurityAuditEntry(
      id: 'audit_${DateTime.now().millisecondsSinceEpoch}',
      timestamp: DateTime.now(),
      eventType: eventType,
      description: description,
      severity: severity,
      metadata: metadata,
    );

    await _repository.addAuditLog(entry);

    _publishEvent(eventType, description, severity, metadata);
  }

  Future<List<SecurityAuditEntry>> getLogs() async {
    return _repository.getAuditLogs();
  }

  void _publishEvent(
    String eventType,
    String description,
    AuditSeverity severity,
    Map<String, dynamic> metadata,
  ) {
    JarvisEventType type;
    switch (eventType) {
      case 'PermissionGranted':
        type = JarvisEventType.permissionGranted;
        break;
      case 'PermissionDenied':
        type = JarvisEventType.permissionDenied;
        break;
      case 'SensitiveActionExecuted':
        type = JarvisEventType.sensitiveActionExecuted;
        break;
      case 'SettingsChanged':
        type = JarvisEventType.settingsChanged;
        break;
      case 'PrivacyDataDeleted':
        type = JarvisEventType.privacyDataDeleted;
        break;
      case 'SecurityViolation':
        type = JarvisEventType.securityViolation;
        break;
      default:
        type = JarvisEventType.developerLogCreated;
        break;
    }

    _eventBus?.publish(
      JarvisEvent(
        eventType: type,
        sourceEngine: 'AuditLogger',
        targetEngine: 'SecurityEngine',
        payload: {
          'description': description,
          'severity': severity.name,
          'timestamp': DateTime.now().toIso8601String(),
          ...metadata,
        },
      ),
    );
  }
}
