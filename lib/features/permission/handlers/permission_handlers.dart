import 'package:permission_handler/permission_handler.dart';
import '../models/jarvis_permission.dart';
import '../models/jarvis_permission_status.dart';
import 'base_permission_handler.dart';

class MicrophonePermissionHandler extends BasePermissionHandler {
  @override
  JarvisPermission get permission => JarvisPermission.microphone;

  @override
  Future<JarvisPermissionStatus> checkStatus() =>
      safeCheckStatus(() => Permission.microphone.status);

  @override
  Future<JarvisPermissionStatus> requestPermission() =>
      safeRequestPermission(() => Permission.microphone.request());
}

class CameraPermissionHandler extends BasePermissionHandler {
  @override
  JarvisPermission get permission => JarvisPermission.camera;

  @override
  Future<JarvisPermissionStatus> checkStatus() =>
      safeCheckStatus(() => Permission.camera.status);

  @override
  Future<JarvisPermissionStatus> requestPermission() =>
      safeRequestPermission(() => Permission.camera.request());
}

class ContactsPermissionHandler extends BasePermissionHandler {
  @override
  JarvisPermission get permission => JarvisPermission.contacts;

  @override
  Future<JarvisPermissionStatus> checkStatus() =>
      safeCheckStatus(() => Permission.contacts.status);

  @override
  Future<JarvisPermissionStatus> requestPermission() =>
      safeRequestPermission(() => Permission.contacts.request());
}

class PhonePermissionHandler extends BasePermissionHandler {
  @override
  JarvisPermission get permission => JarvisPermission.phone;

  @override
  Future<JarvisPermissionStatus> checkStatus() =>
      safeCheckStatus(() => Permission.phone.status);

  @override
  Future<JarvisPermissionStatus> requestPermission() =>
      safeRequestPermission(() => Permission.phone.request());
}

class SmsPermissionHandler extends BasePermissionHandler {
  @override
  JarvisPermission get permission => JarvisPermission.sms;

  @override
  Future<JarvisPermissionStatus> checkStatus() =>
      safeCheckStatus(() => Permission.sms.status);

  @override
  Future<JarvisPermissionStatus> requestPermission() =>
      safeRequestPermission(() => Permission.sms.request());
}

class NotificationPermissionHandler extends BasePermissionHandler {
  @override
  JarvisPermission get permission => JarvisPermission.notification;

  @override
  Future<JarvisPermissionStatus> checkStatus() =>
      safeCheckStatus(() => Permission.notification.status);

  @override
  Future<JarvisPermissionStatus> requestPermission() =>
      safeRequestPermission(() => Permission.notification.request());
}

class LocationPermissionHandler extends BasePermissionHandler {
  @override
  JarvisPermission get permission => JarvisPermission.location;

  @override
  Future<JarvisPermissionStatus> checkStatus() =>
      safeCheckStatus(() => Permission.location.status);

  @override
  Future<JarvisPermissionStatus> requestPermission() =>
      safeRequestPermission(() => Permission.location.request());
}

class BluetoothPermissionHandler extends BasePermissionHandler {
  @override
  JarvisPermission get permission => JarvisPermission.bluetooth;

  @override
  Future<JarvisPermissionStatus> checkStatus() =>
      safeCheckStatus(() => Permission.bluetooth.status);

  @override
  Future<JarvisPermissionStatus> requestPermission() =>
      safeRequestPermission(() => Permission.bluetooth.request());
}

class StoragePermissionHandler extends BasePermissionHandler {
  @override
  JarvisPermission get permission => JarvisPermission.storage;

  @override
  Future<JarvisPermissionStatus> checkStatus() =>
      safeCheckStatus(() => Permission.storage.status);

  @override
  Future<JarvisPermissionStatus> requestPermission() =>
      safeRequestPermission(() => Permission.storage.request());
}

class CalendarPermissionHandler extends BasePermissionHandler {
  @override
  JarvisPermission get permission => JarvisPermission.calendar;

  @override
  Future<JarvisPermissionStatus> checkStatus() =>
      safeCheckStatus(() => Permission.calendarFullAccess.status);

  @override
  Future<JarvisPermissionStatus> requestPermission() =>
      safeRequestPermission(() => Permission.calendarFullAccess.request());
}

class AlarmPermissionHandler extends BasePermissionHandler {
  @override
  JarvisPermission get permission => JarvisPermission.alarm;

  @override
  Future<JarvisPermissionStatus> checkStatus() =>
      safeCheckStatus(() => Permission.scheduleExactAlarm.status);

  @override
  Future<JarvisPermissionStatus> requestPermission() =>
      safeRequestPermission(() => Permission.scheduleExactAlarm.request());
}

class BatteryOptimizationPermissionHandler extends BasePermissionHandler {
  @override
  JarvisPermission get permission => JarvisPermission.batteryOptimization;

  @override
  Future<JarvisPermissionStatus> checkStatus() =>
      safeCheckStatus(() => Permission.ignoreBatteryOptimizations.status);

  @override
  Future<JarvisPermissionStatus> requestPermission() =>
      safeRequestPermission(() => Permission.ignoreBatteryOptimizations.request());
}

class ForegroundServicePermissionHandler extends BasePermissionHandler {
  @override
  JarvisPermission get permission => JarvisPermission.foregroundService;

  @override
  Future<JarvisPermissionStatus> checkStatus() =>
      safeCheckStatus(() => Permission.notification.status);

  @override
  Future<JarvisPermissionStatus> requestPermission() =>
      safeRequestPermission(() => Permission.notification.request());
}
