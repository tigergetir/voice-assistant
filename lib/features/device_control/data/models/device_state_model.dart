import '../../domain/entities/device_state_entity.dart';

class DeviceStateModel {
  final int batteryLevel;
  final bool isCharging;
  final String networkType;
  final bool wifiEnabled;
  final bool bluetoothEnabled;
  final bool doNotDisturbEnabled;
  final bool flashlightAvailable;
  final bool flashlightEnabled;
  final int mediaVolume;
  final int ringerVolume;
  final int notificationVolume;
  final String lastUpdatedIso;

  const DeviceStateModel({
    required this.batteryLevel,
    required this.isCharging,
    required this.networkType,
    required this.wifiEnabled,
    required this.bluetoothEnabled,
    required this.doNotDisturbEnabled,
    required this.flashlightAvailable,
    required this.flashlightEnabled,
    required this.mediaVolume,
    required this.ringerVolume,
    required this.notificationVolume,
    required this.lastUpdatedIso,
  });

  factory DeviceStateModel.fromEntity(DeviceStateEntity entity) {
    return DeviceStateModel(
      batteryLevel: entity.batteryLevel,
      isCharging: entity.isCharging,
      networkType: entity.networkType,
      wifiEnabled: entity.wifiEnabled,
      bluetoothEnabled: entity.bluetoothEnabled,
      doNotDisturbEnabled: entity.doNotDisturbEnabled,
      flashlightAvailable: entity.flashlightAvailable,
      flashlightEnabled: entity.flashlightEnabled,
      mediaVolume: entity.mediaVolume,
      ringerVolume: entity.ringerVolume,
      notificationVolume: entity.notificationVolume,
      lastUpdatedIso: entity.lastUpdated.toIso8601String(),
    );
  }

  DeviceStateEntity toEntity() {
    return DeviceStateEntity(
      batteryLevel: batteryLevel,
      isCharging: isCharging,
      networkType: networkType,
      wifiEnabled: wifiEnabled,
      bluetoothEnabled: bluetoothEnabled,
      doNotDisturbEnabled: doNotDisturbEnabled,
      flashlightAvailable: flashlightAvailable,
      flashlightEnabled: flashlightEnabled,
      mediaVolume: mediaVolume,
      ringerVolume: ringerVolume,
      notificationVolume: notificationVolume,
      lastUpdated: DateTime.tryParse(lastUpdatedIso) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'batteryLevel': batteryLevel,
      'isCharging': isCharging,
      'networkType': networkType,
      'wifiEnabled': wifiEnabled,
      'bluetoothEnabled': bluetoothEnabled,
      'doNotDisturbEnabled': doNotDisturbEnabled,
      'flashlightAvailable': flashlightAvailable,
      'flashlightEnabled': flashlightEnabled,
      'mediaVolume': mediaVolume,
      'ringerVolume': ringerVolume,
      'notificationVolume': notificationVolume,
      'lastUpdatedIso': lastUpdatedIso,
    };
  }

  factory DeviceStateModel.fromJson(Map<String, dynamic> json) {
    return DeviceStateModel(
      batteryLevel: json['batteryLevel'] as int? ?? 85,
      isCharging: json['isCharging'] as bool? ?? false,
      networkType: json['networkType'] as String? ?? 'Wi-Fi',
      wifiEnabled: json['wifiEnabled'] as bool? ?? true,
      bluetoothEnabled: json['bluetoothEnabled'] as bool? ?? true,
      doNotDisturbEnabled: json['doNotDisturbEnabled'] as bool? ?? false,
      flashlightAvailable: json['flashlightAvailable'] as bool? ?? true,
      flashlightEnabled: json['flashlightEnabled'] as bool? ?? false,
      mediaVolume: json['mediaVolume'] as int? ?? 50,
      ringerVolume: json['ringerVolume'] as int? ?? 70,
      notificationVolume: json['notificationVolume'] as int? ?? 70,
      lastUpdatedIso: json['lastUpdatedIso'] as String? ?? DateTime.now().toIso8601String(),
    );
  }
}
