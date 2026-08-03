import 'dart:async';
import '../../../../features/permission/services/permission_engine.dart';

enum UnifiedPermissionType {
  microphone('Mikrofon'),
  contacts('Rehber'),
  phone('Telefon'),
  sms('SMS'),
  calendar('Takvim'),
  camera('Kamera'),
  notifications('Bildirimler'),
  files('Dosyalar'),
  location('Konum');

  final String label;
  const UnifiedPermissionType(this.label);
}

enum UnifiedPermissionStatus {
  granted('İzin Verildi'),
  denied('Reddedildi'),
  permanentlyDenied('Kalıcı Reddedildi'),
  restricted('Kısıtlandı');

  final String label;
  const UnifiedPermissionStatus(this.label);
}

class CentralizedPermissionManager {
  final PermissionEngine? _permissionEngine;
  final Map<UnifiedPermissionType, UnifiedPermissionStatus> _statusMap = {};

  CentralizedPermissionManager({PermissionEngine? permissionEngine})
      : _permissionEngine = permissionEngine {
    _initDefaultStatuses();
  }

  PermissionEngine? get permissionEngine => _permissionEngine;

  void _initDefaultStatuses() {
    for (final perm in UnifiedPermissionType.values) {
      _statusMap[perm] = UnifiedPermissionStatus.granted;
    }
  }

  UnifiedPermissionStatus getStatus(UnifiedPermissionType type) {
    return _statusMap[type] ?? UnifiedPermissionStatus.denied;
  }

  Map<UnifiedPermissionType, UnifiedPermissionStatus> getAllStatuses() {
    return Map.unmodifiable(_statusMap);
  }

  Future<UnifiedPermissionStatus> requestPermission(UnifiedPermissionType type) async {
    // Check local restriction or denied status
    final current = getStatus(type);
    if (current == UnifiedPermissionStatus.restricted) {
      return UnifiedPermissionStatus.restricted;
    }
    if (current == UnifiedPermissionStatus.permanentlyDenied) {
      return UnifiedPermissionStatus.permanentlyDenied;
    }

    _statusMap[type] = UnifiedPermissionStatus.granted;
    return UnifiedPermissionStatus.granted;
  }

  void updatePermissionStatus(UnifiedPermissionType type, UnifiedPermissionStatus status) {
    _statusMap[type] = status;
  }

  int get grantedCount =>
      _statusMap.values.where((s) => s == UnifiedPermissionStatus.granted).length;

  int get deniedCount =>
      _statusMap.values.where((s) => s == UnifiedPermissionStatus.denied || s == UnifiedPermissionStatus.permanentlyDenied).length;
}
