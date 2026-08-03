import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/features/wake_word/domain/simulated_wake_word_provider.dart';
import 'package:jarvis/features/wake_word/models/wake_word_config.dart';
import 'package:jarvis/features/wake_word/models/wake_word_status.dart';
import 'package:jarvis/features/wake_word/services/wake_word_engine.dart';

void main() {
  late EventBus eventBus;
  late SimulatedWakeWordProvider provider;
  late WakeWordEngine engine;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    ApplicationKernel.resetForTesting();
    eventBus = ApplicationKernel().eventBus;
    provider = SimulatedWakeWordProvider();
    engine = WakeWordEngine(
      provider: provider,
      eventBus: eventBus,
      config: const WakeWordConfig(
        wakeWord: 'Jarvis',
        cooldownDuration: Duration(milliseconds: 500),
      ),
    );
    await engine.initialize();
  });

  tearDown(() async {
    await engine.dispose();
  });

  group('Wake Word Engine Unit Tests', () {
    test('Engine transitions to LISTENING on startListening', () async {
      await engine.startListening();
      expect(engine.stateModel.isRunning, true);
      expect(engine.stateModel.status, WakeWordStatus.listening);
    });

    test('Simulated detection triggers WakeWordDetected Event', () async {
      await engine.startListening();

      final expectation = expectLater(
        eventBus.onType(JarvisEventType.wakeWordDetected),
        emits(predicate<dynamic>((evt) => evt.payload['keyword'] == 'Jarvis')),
      );

      provider.triggerSimulatedDetection('Jarvis');
      await expectation;
    });

    test('Cooldown prevents rapid duplicate detections within cooldown period', () async {
      await engine.startListening();

      provider.triggerSimulatedDetection('Jarvis');
      expect(engine.stateModel.lastDetectionTime, isNotNull);

      // Trigger immediately again (within 500ms cooldown)
      provider.triggerSimulatedDetection('Jarvis');
      expect(engine.stateModel.status, WakeWordStatus.cooldown);
    });

    test('WakeWordEngine registers as 6th engine in ApplicationKernel', () async {
      ApplicationKernel().registerEngine(engine);
      await ApplicationKernel().boot();

      expect(ApplicationKernel().registry.registeredEngines.contains(engine), true);
      await ApplicationKernel().shutdown();
    });
  });
}
