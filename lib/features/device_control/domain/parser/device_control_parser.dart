import '../entities/device_query_payload.dart';

abstract final class DeviceControlParser {
  /// Parses raw command string into DeviceQueryPayload
  static DeviceQueryPayload parse(String rawCommand) {
    if (rawCommand.trim().isEmpty) {
      return const DeviceQueryPayload(actionType: DeviceActionType.unknown);
    }

    final text = rawCommand.replaceAll('’', "'").replaceAll(RegExp(r'[.!?]+$'), '').trim();
    final lower = text.toLowerCase();

    // 1. Flashlight On / Off
    if (lower.contains('feneri aç') || lower.contains('el fenerini aç') || lower.contains('ışığı aç') || lower.contains('fener aç')) {
      return const DeviceQueryPayload(actionType: DeviceActionType.flashlightOn);
    }
    if (lower.contains('feneri kapat') || lower.contains('el fenerini kapat') || lower.contains('ışığı kapat') || lower.contains('fener söndür')) {
      return const DeviceQueryPayload(actionType: DeviceActionType.flashlightOff);
    }

    // 2. Wi-Fi Settings Intent
    if (lower.contains('wifi ayarlarını aç') || lower.contains('wi-fi ayarlarını aç') || lower.contains('kablosuz ayarlarını aç') || lower.contains('wifi aç')) {
      return const DeviceQueryPayload(
        actionType: DeviceActionType.openWifiSettings,
        targetSettings: 'wifi',
      );
    }

    // 3. Bluetooth Settings Intent
    if (lower.contains('bluetooth ayarlarını aç') || lower.contains('blütot ayarlarını aç') || lower.contains('bluetooth aç')) {
      return const DeviceQueryPayload(
        actionType: DeviceActionType.openBluetoothSettings,
        targetSettings: 'bluetooth',
      );
    }

    // 4. Battery Level Query
    if (lower.contains('pil durumunu söyle') || lower.contains('pil durumu') || lower.contains('batarya') || lower.contains('pil seviyesi')) {
      return const DeviceQueryPayload(actionType: DeviceActionType.getBatteryInfo);
    }

    // 5. Charging Status Query
    if (lower.contains('şarj oluyor muyum') || lower.contains('şarj durumu') || lower.contains('şarjda mı') || lower.contains('şarj seviyesi')) {
      return const DeviceQueryPayload(actionType: DeviceActionType.getChargingStatus);
    }

    // 6. Network Connectivity Query
    if (lower.contains('internet bağlantımı kontrol et') || lower.contains('bağlantımı kontrol et') || lower.contains('ağ durumu') || lower.contains('internet var mı')) {
      return const DeviceQueryPayload(actionType: DeviceActionType.getNetworkStatus);
    }

    // 7. System Volume Query
    if (lower.contains('ses seviyesini göster') || lower.contains('ses durumunu göster') || lower.contains('ses seviyesi kaç')) {
      return const DeviceQueryPayload(actionType: DeviceActionType.getVolumeLevels);
    }

    return const DeviceQueryPayload(actionType: DeviceActionType.unknown);
  }
}
