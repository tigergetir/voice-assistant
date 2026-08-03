import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/features/background/models/background_service_model.dart';
import 'package:jarvis/features/background/models/background_service_state.dart';
import 'package:jarvis/features/background/services/background_engine.dart';
import 'package:jarvis/features/background/services/battery_optimization_service.dart';
import 'package:jarvis/features/background/services/jarvis_background_service.dart';

class MockJarvisBackgroundService extends JarvisBackgroundService {
  bool _running = false;

  MockJarvisBackgroundService(super.eventBus);

  @override
  Future<void> onInit() async {}

  @override
  Future<bool> startService() async {
    _running = true;
    return true;
  }

  @override
  Future<bool> stopService() async {
    _running = false;
    return true;
  }

  @override
  Future<bool> isServiceRunning() async => _running;
}

class MockBatteryOptimizationService extends BatteryOptimizationService {
  @override
  Future<void> onInit() async {}

  @override
  Future<bool> isBatteryOptimizationIgnored() async => true;
}

void main() {
  late EventBus eventBus;
  late MockJarvisBackgroundService mockBgService;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    ApplicationKernel.resetForTesting();
    eventBus = ApplicationKernel().eventBus;
    mockBgService = MockJarvisBackgroundService(eventBus);
  });

  group('Background Service Engine Unit Tests', () {
    test('BackgroundServiceModel tracks running state and status', () {
      const model = BackgroundServiceModel(
        isRunning: true,
        status: BackgroundServiceState.running,
      );

      expect(model.isRunning, true);
      expect(model.status, BackgroundServiceState.running);
    });

    test('BackgroundEngine registers with ApplicationKernel', () async {
      final engine = BackgroundEngine(mockBgService);
      ApplicationKernel().registerEngine(engine);
      await ApplicationKernel().boot();

      expect(engine.state.code, 'RUNNING');
      await ApplicationKernel().shutdown();
    });
  });
}
