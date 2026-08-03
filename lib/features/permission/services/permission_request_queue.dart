import 'dart:async';
import '../../../core/utils/logger/app_logger.dart';
import '../models/jarvis_permission.dart';
import '../models/jarvis_permission_status.dart';

class PermissionRequestQueue {
  final Future<JarvisPermissionStatus> Function(JarvisPermission permission) _requestExecutor;

  PermissionRequestQueue(this._requestExecutor);

  Future<Map<JarvisPermission, JarvisPermissionStatus>> processQueue(
    List<JarvisPermission> permissions,
  ) async {
    final results = <JarvisPermission, JarvisPermissionStatus>{};
    AppLogger.info('PermissionRequestQueue processing ${permissions.length} permissions sequentially...');

    for (final perm in permissions) {
      AppLogger.info('PermissionRequestQueue executing request for: ${perm.code}');
      final status = await _requestExecutor(perm);
      results[perm] = status;
      // Brief delay between dialogs to ensure smooth UI transition
      await Future.delayed(const Duration(milliseconds: 300));
    }

    return results;
  }
}
