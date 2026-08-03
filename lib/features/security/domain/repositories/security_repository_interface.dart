import '../models/privacy_settings_model.dart';
import '../models/security_audit_entry.dart';

abstract class ISecurityRepository {
  Future<PrivacySettingsModel> getPrivacySettings();
  Future<void> savePrivacySettings(PrivacySettingsModel settings);
  Future<void> addAuditLog(SecurityAuditEntry entry);
  Future<List<SecurityAuditEntry>> getAuditLogs();
  Future<void> clearAuditLogs();
  Future<void> clearAllUserData();
}
