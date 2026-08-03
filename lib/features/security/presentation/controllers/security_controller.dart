import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/kernel/application_kernel.dart';
import '../../../permission/presentation/controllers/permission_controller.dart';
import '../../domain/models/privacy_settings_model.dart';
import '../../domain/models/security_audit_entry.dart';
import '../../repository/security_repository.dart';
import '../../services/audit/audit_logger.dart';
import '../../services/encryption/encryption_service.dart';
import '../../services/permissions/centralized_permission_manager.dart';
import '../../services/privacy/privacy_manager.dart';
import '../../services/security_engine.dart';

final securityRepositoryProvider = Provider<SecurityRepository>((ref) {
  return SecurityRepository();
});

final encryptionServiceProvider = Provider<EncryptionService>((ref) {
  return EncryptionService();
});

final centralizedPermissionManagerProvider = Provider<CentralizedPermissionManager>((ref) {
  final permEngine = ref.watch(permissionEngineProvider);
  return CentralizedPermissionManager(permissionEngine: permEngine);
});

final auditLoggerProvider = Provider<AuditLogger>((ref) {
  final repo = ref.watch(securityRepositoryProvider);
  final kernel = ApplicationKernel();
  return AuditLogger(repository: repo, eventBus: kernel.eventBus);
});

final privacyManagerProvider = Provider<PrivacyManager>((ref) {
  final repo = ref.watch(securityRepositoryProvider);
  final logger = ref.watch(auditLoggerProvider);
  return PrivacyManager(repository: repo, auditLogger: logger);
});

final securityEngineProvider = Provider<SecurityEngine>((ref) {
  final perm = ref.watch(centralizedPermissionManagerProvider);
  final privacy = ref.watch(privacyManagerProvider);
  final enc = ref.watch(encryptionServiceProvider);
  final logger = ref.watch(auditLoggerProvider);
  final kernel = ApplicationKernel();

  return SecurityEngine(
    permissionManager: perm,
    privacyManager: privacy,
    encryptionService: enc,
    auditLogger: logger,
    eventBus: kernel.eventBus,
  );
});

class SecurityState {
  final bool isPrivacyFirst;
  final bool isStorageEncrypted;
  final String lastSensitiveAction;
  final int auditLogCount;
  final int grantedPermissions;
  final int totalPermissions;
  final PrivacySettingsModel settings;
  final List<SecurityAuditEntry> auditLogs;

  const SecurityState({
    this.isPrivacyFirst = true,
    this.isStorageEncrypted = true,
    this.lastSensitiveAction = 'Yok',
    this.auditLogCount = 0,
    this.grantedPermissions = 9,
    this.totalPermissions = 9,
    this.settings = const PrivacySettingsModel(),
    this.auditLogs = const [],
  });

  SecurityState copyWith({
    bool? isPrivacyFirst,
    bool? isStorageEncrypted,
    String? lastSensitiveAction,
    int? auditLogCount,
    int? grantedPermissions,
    int? totalPermissions,
    PrivacySettingsModel? settings,
    List<SecurityAuditEntry>? auditLogs,
  }) {
    return SecurityState(
      isPrivacyFirst: isPrivacyFirst ?? this.isPrivacyFirst,
      isStorageEncrypted: isStorageEncrypted ?? this.isStorageEncrypted,
      lastSensitiveAction: lastSensitiveAction ?? this.lastSensitiveAction,
      auditLogCount: auditLogCount ?? this.auditLogCount,
      grantedPermissions: grantedPermissions ?? this.grantedPermissions,
      totalPermissions: totalPermissions ?? this.totalPermissions,
      settings: settings ?? this.settings,
      auditLogs: auditLogs ?? this.auditLogs,
    );
  }
}

class SecurityController extends StateNotifier<SecurityState> {
  final SecurityEngine _engine;

  SecurityController(this._engine) : super(const SecurityState()) {
    refreshData();
  }

  Future<void> refreshData() async {
    final settings = await _engine.privacyManager.getSettings();
    final logs = await _engine.auditLogger.getLogs();
    final allPerms = _engine.permissionManager.getAllStatuses();
    final granted = _engine.permissionManager.grantedCount;

    state = state.copyWith(
      isPrivacyFirst: settings.privacyFirstMode,
      isStorageEncrypted: settings.encryptLocalStorage,
      lastSensitiveAction: _engine.lastSensitiveAction,
      auditLogCount: logs.length,
      grantedPermissions: granted,
      totalPermissions: allPerms.length,
      settings: settings,
      auditLogs: logs,
    );
  }

  Future<void> wipeAllData() async {
    await _engine.privacyManager.wipeAllUserData();
    await refreshData();
  }

  Future<void> updateSettings(PrivacySettingsModel settings) async {
    await _engine.privacyManager.updateSettings(settings);
    await refreshData();
  }
}

final securityControllerProvider =
    StateNotifierProvider<SecurityController, SecurityState>((ref) {
  final engine = ref.watch(securityEngineProvider);
  return SecurityController(engine);
});
