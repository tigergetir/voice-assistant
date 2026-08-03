import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/core/kernel/kernel_provider.dart';
import 'package:jarvis/features/voice_experience/presentation/controllers/voice_experience_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('flutter.baseflow.com/permissions/methods'),
      (MethodCall methodCall) async {
        if (methodCall.method == 'checkPermissionStatus') return 1;
        if (methodCall.method == 'requestPermissions') return {0: 1};
        return null;
      },
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugin.csdcorp.com/speech_to_text'),
      (MethodCall methodCall) async {
        return true;
      },
    );
  });

  setUp(() {
    ApplicationKernel.resetForTesting();
  });

  test('Full Integration Test: VoiceExperienceEngine registers and boots in ApplicationKernel', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final kernel = container.read(applicationKernelProvider);
    await Future.delayed(const Duration(milliseconds: 200));

    expect(kernel.isInitialized, isTrue);

    final voiceExpEngine = container.read(voiceExperienceEngineProvider);
    expect(kernel.registry.getEngine(voiceExpEngine.id), isNotNull);

    bool sessionEventReceived = false;
    kernel.eventBus.onType(JarvisEventType.voiceSessionStarted).listen((_) {
      sessionEventReceived = true;
    });

    voiceExpEngine.startVoiceSession();
    await Future.delayed(const Duration(milliseconds: 50));
    expect(sessionEventReceived, isTrue);

    voiceExpEngine.stopVoiceSession();
  });
}
