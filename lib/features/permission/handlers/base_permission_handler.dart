import 'package:permission_handler/permission_handler.dart';
import '../models/jarvis_permission.dart';
import '../models/jarvis_permission_status.dart';

abstract class BasePermissionHandler {
  JarvisPermission get permission;

  Future<JarvisPermissionStatus> checkStatus();

  Future<JarvisPermissionStatus> requestPermission();

  Future<bool> openSettings() async {
    try {
      return await openAppSettings();
    } catch (e) {
      return false;
    }
  }

  Future<JarvisPermissionStatus> safeCheckStatus(Future<PermissionStatus> Function() check) async {
    try {
      final status = await check();
      return mapStatus(status);
    } catch (e) {
      return JarvisPermissionStatus.unknown;
    }
  }

  Future<JarvisPermissionStatus> safeRequestPermission(Future<PermissionStatus> Function() request) async {
    try {
      final status = await request();
      return mapStatus(status);
    } catch (e) {
      return JarvisPermissionStatus.unknown;
    }
  }

  JarvisPermissionStatus mapStatus(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
        return JarvisPermissionStatus.granted;
      case PermissionStatus.denied:
        return JarvisPermissionStatus.denied;
      case PermissionStatus.permanentlyDenied:
        return JarvisPermissionStatus.permanentlyDenied;
      case PermissionStatus.restricted:
        return JarvisPermissionStatus.restricted;
      case PermissionStatus.limited:
        return JarvisPermissionStatus.limited;
      default:
        return JarvisPermissionStatus.unknown;
    }
  }
}
