import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/features/security/domain/models/security_audit_entry.dart';
import 'package:jarvis/features/security/repository/security_repository.dart';
import 'package:jarvis/features/security/services/audit/audit_logger.dart';

void main() {
  late AuditLogger auditLogger;
  late SecurityRepository repository;
  late EventBus eventBus;

  setUp(() {
    eventBus = EventBus();
    repository = SecurityRepository();
    auditLogger = AuditLogger(repository: repository, eventBus: eventBus);
  });

  tearDown(() {
    eventBus.dispose();
  });

  test('logEvent stores entry in repository and publishes to EventBus', () async {
    bool eventDispatched = false;
    eventBus.onType(JarvisEventType.securityViolation).listen((_) {
      eventDispatched = true;
    });

    await auditLogger.logEvent(
      eventType: 'SecurityViolation',
      description: 'Unauthorized resource access attempt',
      severity: AuditSeverity.critical,
    );

    await Future.delayed(Duration.zero);
    expect(eventDispatched, isTrue);

    final logs = await auditLogger.getLogs();
    expect(logs.length, equals(1));
    expect(logs.first.eventType, equals('SecurityViolation'));
    expect(logs.first.severity, equals(AuditSeverity.critical));
  });
}
