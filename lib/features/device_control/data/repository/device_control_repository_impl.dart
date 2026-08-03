import '../../domain/entities/device_state_entity.dart';
import '../../domain/repository/device_control_repository.dart';
import '../../../../core/utils/logger/app_logger.dart';

class DeviceControlRepositoryImpl implements DeviceControlRepository {
  DeviceStateEntity _currentState = DeviceStateEntity(
    batteryLevel: 85,
    isCharging: false,
    networkType: 'Wi-Fi',
    wifiEnabled: true,
    bluetoothEnabled: true,
    doNotDisturbEnabled: false,
    flashlightAvailable: true,
    flashlightEnabled: false,
    mediaVolume: 50,
    ringerVolume: 70,
    notificationVolume: 70,
    lastUpdated: DateTime.now(),
  );

  @override
  Future<DeviceStateEntity> getDeviceState() async {
    return _currentState;
  }

  @override
  Future<void> updateDeviceState(DeviceStateEntity state) async {
    _currentState = state;
    AppLogger.info('Device State Snapshot Updated: Bat=${state.batteryLevel}%, Charging=${state.isCharging}, Network=${state.networkType}, Torch=${state.flashlightEnabled}');
  }

  @override
  Future<void> updateFlashlightState(bool enabled) async {
    _currentState = _currentState.copyWith(
      flashlightEnabled: enabled,
      lastUpdated: DateTime.now(),
    );
    AppLogger.info('Flashlight State Updated: Enabled=$enabled');
  }

  @override
  Future<void> updateBatteryState(int level, bool isCharging) async {
    _currentState = _currentState.copyWith(
      batteryLevel: level,
      isCharging: isCharging,
      lastUpdated: DateTime.now(),
    );
    AppLogger.info('Battery State Updated: Level=$level%, Charging=$isCharging');
  }

  @override
  Future<void> updateNetworkState(String type, bool wifiEnabled, bool bluetoothEnabled) async {
    _currentState = _currentState.copyWith(
      networkType: type,
      wifiEnabled: wifiEnabled,
      bluetoothEnabled: bluetoothEnabled,
      lastUpdated: DateTime.now(),
    );
    AppLogger.info('Network State Updated: Type=$type, WiFi=$wifiEnabled, BT=$bluetoothEnabled');
  }
}
