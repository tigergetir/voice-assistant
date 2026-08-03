import 'package:equatable/equatable.dart';

class DeviceStateEntity extends Equatable {
  final int batteryLevel; // 0..100
  final bool isCharging;
  final String networkType; // 'Wi-Fi', 'Mobil Veri', 'Bağlantı Yok'
  final bool wifiEnabled;
  final bool bluetoothEnabled;
  final bool doNotDisturbEnabled;
  final bool flashlightAvailable;
  final bool flashlightEnabled;
  final int mediaVolume;
  final int ringerVolume;
  final int notificationVolume;
  final DateTime lastUpdated;

  const DeviceStateEntity({
    this.batteryLevel = 85,
    this.isCharging = false,
    this.networkType = 'Wi-Fi',
    this.wifiEnabled = true,
    this.bluetoothEnabled = true,
    this.doNotDisturbEnabled = false,
    this.flashlightAvailable = true,
    this.flashlightEnabled = false,
    this.mediaVolume = 50,
    this.ringerVolume = 70,
    this.notificationVolume = 70,
    required this.lastUpdated,
  });

  DeviceStateEntity copyWith({
    int? batteryLevel,
    bool? isCharging,
    String? networkType,
    bool? wifiEnabled,
    bool? bluetoothEnabled,
    bool? doNotDisturbEnabled,
    bool? flashlightAvailable,
    bool? flashlightEnabled,
    int? mediaVolume,
    int? ringerVolume,
    int? notificationVolume,
    DateTime? lastUpdated,
  }) {
    return DeviceStateEntity(
      batteryLevel: batteryLevel ?? this.batteryLevel,
      isCharging: isCharging ?? this.isCharging,
      networkType: networkType ?? this.networkType,
      wifiEnabled: wifiEnabled ?? this.wifiEnabled,
      bluetoothEnabled: bluetoothEnabled ?? this.bluetoothEnabled,
      doNotDisturbEnabled: doNotDisturbEnabled ?? this.doNotDisturbEnabled,
      flashlightAvailable: flashlightAvailable ?? this.flashlightAvailable,
      flashlightEnabled: flashlightEnabled ?? this.flashlightEnabled,
      mediaVolume: mediaVolume ?? this.mediaVolume,
      ringerVolume: ringerVolume ?? this.ringerVolume,
      notificationVolume: notificationVolume ?? this.notificationVolume,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
        batteryLevel,
        isCharging,
        networkType,
        wifiEnabled,
        bluetoothEnabled,
        doNotDisturbEnabled,
        flashlightAvailable,
        flashlightEnabled,
        mediaVolume,
        ringerVolume,
        notificationVolume,
        lastUpdated,
      ];
}
