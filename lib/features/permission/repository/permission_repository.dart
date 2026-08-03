import '../models/jarvis_permission.dart';
import '../models/jarvis_permission_status.dart';

class PermissionRepository {
  final Map<JarvisPermission, JarvisPermissionStatus> _cache = {};

  Map<JarvisPermission, JarvisPermissionStatus> get allPermissions =>
      Map.unmodifiable(_cache);

  JarvisPermissionStatus getStatus(JarvisPermission permission) {
    return _cache[permission] ?? JarvisPermissionStatus.unknown;
  }

  void updateStatus(JarvisPermission permission, JarvisPermissionStatus status) {
    _cache[permission] = status;
  }

  void updateAll(Map<JarvisPermission, JarvisPermissionStatus> statuses) {
    _cache.addAll(statuses);
  }
}
