import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/features/security/repository/security_repository.dart';
import 'package:jarvis/features/security/services/audit/audit_logger.dart';
import 'package:jarvis/features/security/services/encryption/encryption_service.dart';
import 'package:jarvis/features/security/services/permissions/centralized_permission_manager.dart';
import 'package:jarvis/features/security/services/privacy/privacy_manager.dart';
import 'package:jarvis/features/security/services/security_engine.dart';

void main() {
  late SecurityEngine engine;
  late CentralizedPermissionManager permissionManager;
  late PrivacyManager privacyManager;
  late EncryptionService encryptionService;
  late AuditLogger auditLogger;
  late SecurityRepository repository;
  late EventBus eventBus;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    eventBus = EventBus();
    repository = SecurityRepository();
    auditLogger = AuditLogger(repository: repository, eventBus: eventBus);
    permissionManager = CentralizedPermissionManager();
    privacyManager = PrivacyManager(repository: repository, auditLogger: auditLogger);
    encryptionService = EncryptionService();

    engine = SecurityEngine(
      permissionManager: permissionManager,
      privacyManager: privacyManager,
      encryptionService: encryptionService,
      auditLogger: auditLogger,
      eventBus: eventBus,
    );

    await engine.initialize();
  });

  tearDown(() async {
    await engine.dispose();
    eventBus.dispose();
  });

  test('SecurityEngine initializes with correct metadata', () {
    expect(engine.id, equals('engine_security'));
    expect(engine.name, equals('Security Engine'));
  });

  test('validateAndExecuteSensitiveAction succeeds when permission is granted', () async {
    bool executed = false;
    final result = await engine.validateAndExecuteSensitiveAction(
      actionName: 'Send SMS',
      requiredPermission: UnifiedPermissionType.sms,
      action: () async {
        executed = true;
        return true;
      },
    );

    expect(result, isTrue);
    expect(executed, isTrue);
    expect(engine.lastSensitiveAction, equals('Send SMS'));
  });

  test('validateAndExecuteSensitiveAction fails when permission is denied', () async {
    permissionManager.updatePermissionStatus(
      UnifiedPermissionType.camera,
      UnifiedPermissionStatus.denied,
    );

    bool executed = false;
    final result = await engine.validateAndExecuteSensitiveAction(
      actionName: 'Open Camera',
      requiredPermission: UnifiedPermissionType.camera,
      action: () async {
        executed = true;
        return true;
      },
    );

    expect(result, isFalse);
    expect(executed, isFalse);

    final logs = await repository.getAuditLogs();
    expect(logs.any((l) => l.eventType == 'SecurityViolation'), isTrue);
  });
}
