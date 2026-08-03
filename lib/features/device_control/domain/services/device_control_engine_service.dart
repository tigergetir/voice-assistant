import '../../../../core/utils/logger/app_logger.dart';
import '../../../../features/permission/services/permission_engine.dart';
import '../entities/device_control_result.dart';
import '../entities/device_query_payload.dart';
import '../entities/device_state_entity.dart';
import '../parser/device_control_parser.dart';
import '../platform/device_control_platform_service.dart';
import '../repository/device_control_repository.dart';

class DeviceControlEngineService {
  final DeviceControlRepository repository;
  final DeviceControlPlatformService platformService;
  final PermissionEngine permissionEngine;

  DeviceControlEngineService({
    required this.repository,
    required this.platformService,
    required this.permissionEngine,
  });

  Future<void> init() async {
    AppLogger.info('DeviceControlEngineService initialized.');
    await refreshStateSnapshot();
  }

  Future<void> refreshStateSnapshot() async {
    try {
      final batteryInfo = await platformService.getBatteryState();
      final networkInfo = await platformService.getNetworkState();
      final currentState = await repository.getDeviceState();

      final updatedState = currentState.copyWith(
        batteryLevel: batteryInfo['batteryLevel'] as int? ?? currentState.batteryLevel,
        isCharging: batteryInfo['isCharging'] as bool? ?? currentState.isCharging,
        networkType: networkInfo['networkType'] as String? ?? currentState.networkType,
        wifiEnabled: networkInfo['wifiEnabled'] as bool? ?? currentState.wifiEnabled,
        bluetoothEnabled: networkInfo['bluetoothEnabled'] as bool? ?? currentState.bluetoothEnabled,
        lastUpdated: DateTime.now(),
      );

      await repository.updateDeviceState(updatedState);
    } catch (e) {
      AppLogger.info('State snapshot refresh handled silently: $e');
    }
  }

  /// Processes device control and settings commands
  Future<DeviceControlResult> processDeviceCommand(String commandText) async {
    final stopwatch = Stopwatch()..start();
    final payload = DeviceControlParser.parse(commandText);

    switch (payload.actionType) {
      case DeviceActionType.flashlightOn:
        return await setFlashlight(true, stopwatch);
      case DeviceActionType.flashlightOff:
        return await setFlashlight(false, stopwatch);
      case DeviceActionType.getBatteryInfo:
        return await getBatteryInfo(stopwatch);
      case DeviceActionType.getChargingStatus:
        return await getChargingStatus(stopwatch);
      case DeviceActionType.getNetworkStatus:
        return await getNetworkStatus(stopwatch);
      case DeviceActionType.openWifiSettings:
        return await openSettingsPage('wifi', 'Wi-Fi ayarları açılıyor.', stopwatch);
      case DeviceActionType.openBluetoothSettings:
        return await openSettingsPage('bluetooth', 'Bluetooth ayarları açılıyor.', stopwatch);
      case DeviceActionType.getVolumeLevels:
        return await getVolumeLevels(stopwatch);
      case DeviceActionType.unknown:
      default:
        stopwatch.stop();
        return DeviceControlResult.failure(
          responseMessage: 'Cihaz kontrol komutu anlaşılamadı. Lütfen "Feneri aç" veya "Pil durumunu söyle" şeklinde belirtin.',
          errorMessage: 'Tanımlanamayan cihaz kontrol komutu.',
          executionTime: stopwatch.elapsed,
        );
    }
  }

  Future<DeviceControlResult> setFlashlight(bool enable, Stopwatch stopwatch) async {
    final success = await platformService.setFlashlight(enable);
    await repository.updateFlashlightState(enable);
    final currentState = await repository.getDeviceState();
    stopwatch.stop();

    if (!success) {
      return DeviceControlResult.failure(
        responseMessage: 'El feneri kontrol edilemedi.',
        errorMessage: 'Donanım kısıtlaması veya platform hatası.',
        executionTime: stopwatch.elapsed,
        status: 'HARDWARE_UNSUPPORTED',
      );
    }

    return DeviceControlResult.successful(
      responseMessage: enable ? 'El feneri açıldı.' : 'El feneri kapatıldı.',
      executionTime: stopwatch.elapsed,
      deviceState: currentState,
    );
  }

  Future<DeviceControlResult> getBatteryInfo(Stopwatch stopwatch) async {
    await refreshStateSnapshot();
    final state = await repository.getDeviceState();
    stopwatch.stop();

    final chargingText = state.isCharging ? ' ve şu an şarj ediliyor.' : '.';
    return DeviceControlResult.successful(
      responseMessage: 'Mevcut pil seviyeniz %${state.batteryLevel}$chargingText',
      executionTime: stopwatch.elapsed,
      deviceState: state,
    );
  }

  Future<DeviceControlResult> getChargingStatus(Stopwatch stopwatch) async {
    await refreshStateSnapshot();
    final state = await repository.getDeviceState();
    stopwatch.stop();

    final text = state.isCharging
        ? 'Evet, cihazınız şu anda şarj ediliyor (Pil: %${state.batteryLevel}).'
        : 'Hayır, cihazınız şarj edilmiyor (Pil: %${state.batteryLevel}).';

    return DeviceControlResult.successful(
      responseMessage: text,
      executionTime: stopwatch.elapsed,
      deviceState: state,
    );
  }

  Future<DeviceControlResult> getNetworkStatus(Stopwatch stopwatch) async {
    await refreshStateSnapshot();
    final state = await repository.getDeviceState();
    stopwatch.stop();

    final text = state.networkType == 'Bağlantı Yok'
        ? 'Şu anda bir internet bağlantınız bulunmuyor.'
        : 'Şu anda ${state.networkType} ağı üzerinden internete bağlısınız.';

    return DeviceControlResult.successful(
      responseMessage: text,
      executionTime: stopwatch.elapsed,
      deviceState: state,
    );
  }

  Future<DeviceControlResult> openSettingsPage(String type, String message, Stopwatch stopwatch) async {
    final success = await platformService.openSettingsPage(type);
    final state = await repository.getDeviceState();
    stopwatch.stop();

    if (!success) {
      return DeviceControlResult.failure(
        responseMessage: 'Ayar ekranı açılırken hata oluştu.',
        errorMessage: 'Ayar Intent başlatılamadı.',
        executionTime: stopwatch.elapsed,
        status: 'PLATFORM_ERROR',
      );
    }

    return DeviceControlResult.successful(
      responseMessage: message,
      executionTime: stopwatch.elapsed,
      deviceState: state,
    );
  }

  Future<DeviceControlResult> getVolumeLevels(Stopwatch stopwatch) async {
    final state = await repository.getDeviceState();
    stopwatch.stop();

    return DeviceControlResult.successful(
      responseMessage: 'Medya Sesi: %${state.mediaVolume}, Zil Sesi: %${state.ringerVolume}, Bildirim: %${state.notificationVolume}',
      executionTime: stopwatch.elapsed,
      deviceState: state,
    );
  }

  Future<DeviceStateEntity> getCurrentDeviceState() async {
    await refreshStateSnapshot();
    return await repository.getDeviceState();
  }

  Future<void> dispose() async {}
}
