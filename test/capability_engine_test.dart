import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/features/capability/models/capability_status.dart';
import 'package:jarvis/features/capability/services/capability_engine.dart';

void main() {
  late EventBus eventBus;
  late CapabilityEngine engine;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    ApplicationKernel.resetForTesting();
    eventBus = ApplicationKernel().eventBus;
    engine = CapabilityEngine(eventBus: eventBus);
    await engine.initialize();
  });

  tearDown(() async {
    await engine.dispose();
  });

  group('Capability Engine Unit Tests', () {
    test('CapabilityEngine initializes 11 default capabilities', () {
      expect(engine.getCapabilities().length, 11);
      expect(engine.state.code, 'READY');
    });

    test('Executing registered capability returns successful CapabilityResultModel', () async {
      final result = await engine.executeCapability('cap_open_app', {'appName': 'Chrome'});

      expect(result.success, true);
      expect(result.message, contains('Chrome'));
    });

    test('Executing capability publishes capabilityExecuted event to EventBus', () async {
      final expectation = expectLater(
        eventBus.onType(JarvisEventType.capabilityExecuted),
        emits(predicate<dynamic>((evt) => evt.payload['capabilityId'] == 'cap_browser')),
      );

      await engine.executeCapability('cap_browser', {'url': 'https://google.com'});
      await expectation;
    });

    test('Disabling capability changes status to DISABLED and prevents execution', () async {
      engine.disableCapability('cap_camera');
      expect(engine.getCapabilityStatus('cap_camera'), CapabilityStatus.disabled);

      final result = await engine.executeCapability('cap_camera', {});
      expect(result.success, false);
      expect(result.message, contains('devre dışı'));
    });

    test('CapabilityEngine registers as 8th engine in ApplicationKernel', () async {
      ApplicationKernel().registerEngine(engine);
      await ApplicationKernel().boot();

      expect(ApplicationKernel().registry.registeredEngines.contains(engine), true);
      await ApplicationKernel().shutdown();
    });
  });
}
