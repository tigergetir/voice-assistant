import 'dart:async';

import '../../../../core/bus/event_bus.dart';
import '../../../../core/engine/base_engine.dart';
import '../../../../core/events/jarvis_event_type.dart';
import '../../../../core/utils/logger/app_logger.dart';
import '../domain/models/security_audit_entry.dart';
import 'audit/audit_logger.dart';
import 'encryption/encryption_service.dart';
import 'permissions/centralized_permission_manager.dart';
import 'privacy/privacy_manager.dart';

class SecurityEngine extends BaseEngine {
  final CentralizedPermissionManager permissionManager;
  final PrivacyManager privacyManager;
  final EncryptionService encryptionService;
  final AuditLogger auditLogger;
  final EventBus? eventBus;

  StreamSubscription? _eventSub;
  String _lastSensitiveAction = 'Yok';

  SecurityEngine({
    required this.permissionManager,
    required this.privacyManager,
    required this.encryptionService,
    required this.auditLogger,
    this.eventBus,
  }) : super(
          id: 'engine_security',
          name: 'Security Engine',
        );

  String get lastSensitiveAction => _lastSensitiveAction;

  @override
  Future<void> onInitialize() async {
    _subscribeToEvents();
    AppLogger.info('SecurityEngine initialized successfully with Privacy First policy.');
  }

  void _subscribeToEvents() {
    if (eventBus == null) return;
    _eventSub = eventBus!.stream.listen((event) {
      if (event.eventType == JarvisEventType.permissionDenied ||
          event.eventType == JarvisEventType.permissionPermanentlyDenied) {
        auditLogger.logEvent(
          eventType: 'PermissionDenied',
          description: 'İzin reddedildi: ${event.payload}',
          severity: AuditSeverity.warning,
        );
      } else if (event.eventType == JarvisEventType.permissionGranted) {
        auditLogger.logEvent(
          eventType: 'PermissionGranted',
          description: 'İzin verildi: ${event.payload}',
          severity: AuditSeverity.info,
        );
      }
    });
  }

  Future<bool> validateAndExecuteSensitiveAction({
    required String actionName,
    required Future<bool> Function() action,
    UnifiedPermissionType? requiredPermission,
  }) async {
    _lastSensitiveAction = actionName;

    if (requiredPermission != null) {
      final status = permissionManager.getStatus(requiredPermission);
      if (status != UnifiedPermissionStatus.granted) {
        await auditLogger.logEvent(
          eventType: 'SecurityViolation',
          description: 'Hassas işlem ($actionName) reddedildi: Gerekli izin ($requiredPermission) verilmedi.',
          severity: AuditSeverity.warning,
          metadata: {'action': actionName, 'permission': requiredPermission.name},
        );
        return false;
      }
    }

    try {
      final success = await action();
      if (success) {
        await auditLogger.logEvent(
          eventType: 'SensitiveActionExecuted',
          description: 'Hassas işlem güvenle çalıştırıldı: $actionName',
          severity: AuditSeverity.info,
          metadata: {'action': actionName},
        );
      }
      return success;
    } catch (e, stackTrace) {
      AppLogger.error('Error executing sensitive action: $actionName', e, stackTrace);
      await auditLogger.logEvent(
        eventType: 'SecurityViolation',
        description: 'Hassas işlem yürütülürken hata veya güvenlik ihlali algılandı: $actionName ($e)',
        severity: AuditSeverity.critical,
        metadata: {'action': actionName, 'error': e.toString()},
      );
      return false;
    }
  }

  @override
  Future<void> onDispose() async {
    await _eventSub?.cancel();
    AppLogger.info('SecurityEngine disposed.');
  }
}
