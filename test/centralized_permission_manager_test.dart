import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/security/services/permissions/centralized_permission_manager.dart';

void main() {
  late CentralizedPermissionManager permissionManager;

  setUp(() {
    permissionManager = CentralizedPermissionManager();
  });

  test('CentralizedPermissionManager tracks 9 core permissions', () {
    final all = permissionManager.getAllStatuses();
    expect(all.length, equals(9));
  });

  test('updatePermissionStatus modifies state correctly', () {
    permissionManager.updatePermissionStatus(
      UnifiedPermissionType.location,
      UnifiedPermissionStatus.denied,
    );

    expect(
      permissionManager.getStatus(UnifiedPermissionType.location),
      equals(UnifiedPermissionStatus.denied),
    );
    expect(permissionManager.deniedCount, equals(1));
    expect(permissionManager.grantedCount, equals(8));
  });

  test('requestPermission returns restricted status when permission is restricted', () async {
    permissionManager.updatePermissionStatus(
      UnifiedPermissionType.camera,
      UnifiedPermissionStatus.restricted,
    );

    final status = await permissionManager.requestPermission(UnifiedPermissionType.camera);
    expect(status, equals(UnifiedPermissionStatus.restricted));
  });
}
