import '../domain/models/privacy_settings_model.dart';
import '../domain/models/security_audit_entry.dart';
import '../domain/repositories/security_repository_interface.dart';

class SecurityRepository implements ISecurityRepository {
  PrivacySettingsModel _settings = const PrivacySettingsModel();
  final List<SecurityAuditEntry> _auditLogs = [];

  @override
  Future<PrivacySettingsModel> getPrivacySettings() async {
    return _settings;
  }

  @override
  Future<void> savePrivacySettings(PrivacySettingsModel settings) async {
    _settings = settings;
  }

  @override
  Future<void> addAuditLog(SecurityAuditEntry entry) async {
    _auditLogs.insert(0, entry);
  }

  @override
  Future<List<SecurityAuditEntry>> getAuditLogs() async {
    return List.unmodifiable(_auditLogs);
  }

  @override
  Future<void> clearAuditLogs() async {
    _auditLogs.clear();
  }

  @override
  Future<void> clearAllUserData() async {
    _auditLogs.clear();
    _settings = _settings.copyWith(
      lastDataWipeDate: DateTime.now(),
      localDataUsageBytes: 0,
    );
  }
}
