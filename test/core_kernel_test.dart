import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/diagnostics/diagnostics_service.dart';
import 'package:jarvis/core/events/jarvis_event.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/core/health/health_monitor.dart';
import 'package:jarvis/core/health/health_state.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/core/lifecycle/engine_lifecycle_state.dart';
import 'package:jarvis/features/action/services/action_engine.dart';
import 'package:jarvis/features/action/services/action_engine_service.dart';
import 'package:jarvis/features/action/services/app_launcher_service.dart';
import 'package:jarvis/features/command/services/command_engine.dart';
import 'package:jarvis/features/command/services/command_engine_service.dart';
import 'package:jarvis/features/response/services/response_engine.dart';
import 'package:jarvis/features/response/services/response_engine_service.dart';
import 'package:jarvis/features/response/services/tts_service.dart';
import 'package:jarvis/features/voice/services/voice_engine.dart';
import 'package:jarvis/features/voice/services/voice_service.dart';

class MockTtsService extends TtsService {
  @override
  Future<void> onInit() async {}
  @override
  Future<void> speak(String text) async {}
}

class MockVoiceService extends VoiceService {
  @override
  Future<void> onInit() async {}
}

class MockAppLauncherService extends AppLauncherService {
  @override
  Future<void> onInit() async {}
}

void main() {
  late ApplicationKernel kernel;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    ApplicationKernel.resetForTesting();
    kernel = ApplicationKernel();

    final voiceService = MockVoiceService();
    final commandService = CommandEngineService();
    final responseService = ResponseEngineService(MockTtsService());
    final actionService = ActionEngineService(MockAppLauncherService());

    kernel.registerEngine(VoiceEngine(voiceService));
    kernel.registerEngine(CommandEngine(commandService));
    kernel.registerEngine(ResponseEngine(responseService));
    kernel.registerEngine(ActionEngine(actionService));

    await kernel.boot();
  });

  tearDown(() async {
    await kernel.shutdown();
  });

  group('Core Engine (Application Kernel) Unit Tests', () {
    test('Kernel boots all 4 engines into running state', () {
      final engines = kernel.registry.registeredEngines;
      expect(engines.length, 4);

      for (final engine in engines) {
        expect(engine.state, EngineLifecycleState.running);
      }
    });

    test('EventBus publishes and broadcasts JarvisEvent', () async {
      final expectation = expectLater(
        kernel.eventBus.onType(JarvisEventType.speechRecognized),
        emits(predicate<JarvisEvent>((evt) => evt.payload == 'Spotify aç')),
      );

      kernel.eventBus.publish(
        JarvisEvent(
          sourceEngine: 'VOICE_ENGINE',
          targetEngine: 'COMMAND_ENGINE',
          eventType: JarvisEventType.speechRecognized,
          payload: 'Spotify aç',
        ),
      );

      await expectation;
    });

    test('HealthMonitor reports healthy state for all running engines', () {
      final monitor = HealthMonitor(kernel);
      expect(monitor.checkOverallHealth(), HealthState.healthy);
    });

    test('DiagnosticsService generates complete SystemDiagnosticsModel snapshot', () {
      final diagnostics = DiagnosticsService(kernel).getDiagnosticsSnapshot();

      expect(diagnostics.runningEnginesCount, 4);
      expect(diagnostics.overallHealth, HealthState.healthy);
      expect(diagnostics.engineStates.length, 4);
      expect(diagnostics.appVersion, contains('JARVIS'));
    });
  });
}
