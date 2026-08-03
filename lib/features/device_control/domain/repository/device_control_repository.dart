import '../entities/device_state_entity.dart';

abstract class DeviceControlRepository {
  Future<DeviceStateEntity> getDeviceState();
  Future<void> updateDeviceState(DeviceStateEntity state);
  Future<void> updateFlashlightState(bool enabled);
  Future<void> updateBatteryState(int level, bool isCharging);
  Future<void> updateNetworkState(String type, bool wifiEnabled, bool bluetoothEnabled);
}
