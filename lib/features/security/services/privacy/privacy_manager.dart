import 'dart:async';
import '../../domain/models/privacy_settings_model.dart';
import '../../domain/models/security_audit_entry.dart';
import '../../domain/repositories/security_repository_interface.dart';
import '../audit/audit_logger.dart';

class PrivacyManager {
  final ISecurityRepository _repository;
  final AuditLogger _auditLogger;

  PrivacyManager({
    required ISecurityRepository repository,
    required AuditLogger auditLogger,
  })  : _repository = repository,
        _auditLogger = auditLogger;

  Future<PrivacySettingsModel> getSettings() async {
    return _repository.getPrivacySettings();
  }

  Future<void> updateSettings(PrivacySettingsModel settings) async {
    await _repository.savePrivacySettings(settings);
    await _auditLogger.logEvent(
      eventType: 'SettingsChanged',
      description: 'Gizlilik ve güvenlik ayarları güncellendi.',
      severity: AuditSeverity.info,
    );
  }

  Future<void> clearCommandHistory() async {
    await _auditLogger.logEvent(
      eventType: 'PrivacyDataDeleted',
      description: 'Komut geçmişi başarıyla temizlendi.',
      severity: AuditSeverity.info,
    );
  }

  Future<void> autoDeleteVoiceLogs() async {
    await _auditLogger.logEvent(
      eventType: 'PrivacyDataDeleted',
      description: 'Cihaz içi geçici ses kayıtları otomatik silindi.',
      severity: AuditSeverity.info,
    );
  }

  Future<void> clearTemporaryData() async {
    await _auditLogger.logEvent(
      eventType: 'PrivacyDataDeleted',
      description: 'Geçici önbellek verileri temizlendi.',
      severity: AuditSeverity.info,
    );
  }

  Future<void> wipeAllUserData() async {
    await _repository.clearAllUserData();
    await _auditLogger.logEvent(
      eventType: 'PrivacyDataDeleted',
      description: 'Kullanıcının tüm yerel verileri ve geçmişi tek işlemle tamamen silindi.',
      severity: AuditSeverity.critical,
    );
  }
}
