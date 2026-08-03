import 'package:equatable/equatable.dart';

enum DeviceActionType {
  flashlightOn,
  flashlightOff,
  getBatteryInfo,
  getChargingStatus,
  getNetworkStatus,
  openWifiSettings,
  openBluetoothSettings,
  getVolumeLevels,
  unknown,
}

class DeviceQueryPayload extends Equatable {
  final DeviceActionType actionType;
  final String? targetSettings;

  const DeviceQueryPayload({
    required this.actionType,
    this.targetSettings,
  });

  @override
  List<Object?> get props => [actionType, targetSettings];
}
