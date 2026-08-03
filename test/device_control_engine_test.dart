import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/device_control/data/repository/device_control_repository_impl.dart';
import 'package:jarvis/features/device_control/domain/entities/device_query_payload.dart';
import 'package:jarvis/features/device_control/domain/parser/device_control_parser.dart';
import 'package:jarvis/features/device_control/domain/platform/device_control_platform_service.dart';
import 'package:jarvis/features/device_control/domain/services/device_control_engine_service.dart';
import 'package:jarvis/features/permission/repository/permission_repository.dart';
import 'package:jarvis/features/permission/services/permission_engine.dart';

class TestDeviceControlPlatformService extends DeviceControlPlatformServiceImpl {
  bool flashlightState = false;
  final List<String> openedSettings = [];

  @override
  Future<bool> setFlashlight(bool enable) async {
    flashlightState = enable;
    return true;
  }

  @override
  Future<bool> openSettingsPage(String settingsType) async {
    openedSettings.add(settingsType);
    return true;
  }

  @override
  Future<Map<String, dynamic>> getBatteryState() async {
    return {
      'batteryLevel': 92,
      'isCharging': true,
    };
  }

  @override
  Future<Map<String, dynamic>> getNetworkState() async {
    return {
      'networkType': 'Wi-Fi',
      'wifiEnabled': true,
      'bluetoothEnabled': true,
    };
  }
}

void main() {
  late DeviceControlRepositoryImpl repository;
  late TestDeviceControlPlatformService platformService;
  late PermissionRepository permissionRepository;
  late PermissionEngine permissionEngine;
  late DeviceControlEngineService service;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    repository = DeviceControlRepositoryImpl();
    platformService = TestDeviceControlPlatformService();

    permissionRepository = PermissionRepository();
    permissionEngine = PermissionEngine(repository: permissionRepository);
    await permissionEngine.initialize();

    service = DeviceControlEngineService(
      repository: repository,
      platformService: platformService,
      permissionEngine: permissionEngine,
    );
    await service.init();
  });

  group('Sprint 21 - Device Control Engine Unit Tests', () {
    test('1. DeviceControlParser extracts actions and settings intents correctly', () {
      final p1 = DeviceControlParser.parse("Feneri aç.");
      expect(p1.actionType, equals(DeviceActionType.flashlightOn));

      final p2 = DeviceControlParser.parse("Feneri kapat.");
      expect(p2.actionType, equals(DeviceActionType.flashlightOff));

      final p3 = DeviceControlParser.parse("Wi-Fi ayarlarını aç.");
      expect(p3.actionType, equals(DeviceActionType.openWifiSettings));

      final p4 = DeviceControlParser.parse("Bluetooth ayarlarını aç.");
      expect(p4.actionType, equals(DeviceActionType.openBluetoothSettings));

      final p5 = DeviceControlParser.parse("Pil durumunu söyle.");
      expect(p5.actionType, equals(DeviceActionType.getBatteryInfo));

      final p6 = DeviceControlParser.parse("Şarj oluyor muyum?");
      expect(p6.actionType, equals(DeviceActionType.getChargingStatus));

      final p7 = DeviceControlParser.parse("İnternet bağlantımı kontrol et.");
      expect(p7.actionType, equals(DeviceActionType.getNetworkStatus));

      final p8 = DeviceControlParser.parse("Ses seviyesini göster.");
      expect(p8.actionType, equals(DeviceActionType.getVolumeLevels));
    });

    test('2. Flashlight turn on ("Feneri aç.")', () async {
      final result = await service.processDeviceCommand("Feneri aç.");

      expect(result.success, isTrue);
      expect(result.responseMessage, contains('açıldı'));
      expect(platformService.flashlightState, isTrue);
      final state = await repository.getDeviceState();
      expect(state.flashlightEnabled, isTrue);
    });

    test('3. Flashlight turn off ("Feneri kapat.")', () async {
      final result = await service.processDeviceCommand("Feneri kapat.");

      expect(result.success, isTrue);
      expect(result.responseMessage, contains('kapatıldı'));
      expect(platformService.flashlightState, isFalse);
      final state = await repository.getDeviceState();
      expect(state.flashlightEnabled, isFalse);
    });

    test('4. Battery query ("Pil durumunu söyle.")', () async {
      final result = await service.processDeviceCommand("Pil durumunu söyle.");

      expect(result.success, isTrue);
      expect(result.responseMessage, contains('92'));
      expect(result.responseMessage, contains('şarj ediliyor'));
    });

    test('5. Charging status query ("Şarj oluyor muyum?")', () async {
      final result = await service.processDeviceCommand("Şarj oluyor muyum?");

      expect(result.success, isTrue);
      expect(result.responseMessage, contains('Evet'));
    });

    test('6. Open Wi-Fi settings ("Wi-Fi ayarlarını aç.")', () async {
      final result = await service.processDeviceCommand("Wi-Fi ayarlarını aç.");

      expect(result.success, isTrue);
      expect(platformService.openedSettings, contains('wifi'));
      expect(result.responseMessage, contains('açılıyor'));
    });

    test('7. Open Bluetooth settings ("Bluetooth ayarlarını aç.")', () async {
      final result = await service.processDeviceCommand("Bluetooth ayarlarını aç.");

      expect(result.success, isTrue);
      expect(platformService.openedSettings, contains('bluetooth'));
      expect(result.responseMessage, contains('açılıyor'));
    });

    test('8. Network connection check ("İnternet bağlantımı kontrol et.")', () async {
      final result = await service.processDeviceCommand("İnternet bağlantımı kontrol et.");

      expect(result.success, isTrue);
      expect(result.responseMessage, contains('Wi-Fi'));
    });
  });
}
