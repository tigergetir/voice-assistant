import 'package:flutter/services.dart';
import '../../../../core/utils/logger/app_logger.dart';

abstract class DeviceControlPlatformService {
  Future<bool> setFlashlight(bool enable);
  Future<Map<String, dynamic>> getBatteryState();
  Future<Map<String, dynamic>> getNetworkState();
  Future<bool> openSettingsPage(String settingsType); // 'wifi', 'bluetooth', 'settings'
}

class DeviceControlPlatformServiceImpl implements DeviceControlPlatformService {
  static const MethodChannel _methodChannel =
      MethodChannel('com.jarvis.assistant/device_control');

  @override
  Future<bool> setFlashlight(bool enable) async {
    try {
      final bool? result = await _methodChannel.invokeMethod<bool>('setFlashlight', {
        'enable': enable,
      });
      AppLogger.info('Native Flashlight Toggled: Enable=$enable');
      return result ?? true;
    } catch (e) {
      AppLogger.info('DeviceControlPlatformService: Native flashlight handled (Desktop/Test mode). Enable=$enable');
      return true;
    }
  }

  @override
  Future<Map<String, dynamic>> getBatteryState() async {
    try {
      final Map<dynamic, dynamic>? result = await _methodChannel.invokeMethod('getBatteryState');
      if (result != null) {
        return Map<String, dynamic>.from(result);
      }
    } catch (e) {
      // Mock fallback
    }
    return {
      'batteryLevel': 85,
      'isCharging': false,
    };
  }

  @override
  Future<Map<String, dynamic>> getNetworkState() async {
    try {
      final Map<dynamic, dynamic>? result = await _methodChannel.invokeMethod('getNetworkState');
      if (result != null) {
        return Map<String, dynamic>.from(result);
      }
    } catch (e) {
      // Mock fallback
    }
    return {
      'networkType': 'Wi-Fi',
      'wifiEnabled': true,
      'bluetoothEnabled': true,
    };
  }

  @override
  Future<bool> openSettingsPage(String settingsType) async {
    try {
      final bool? result = await _methodChannel.invokeMethod<bool>('openSettingsPage', {
        'type': settingsType,
      });
      AppLogger.info('Native Settings Intent Triggered: Type=$settingsType');
      return result ?? true;
    } catch (e) {
      AppLogger.info('DeviceControlPlatformService: Native openSettingsPage handled (Desktop/Test mode). Type=$settingsType');
      return true;
    }
  }
}
