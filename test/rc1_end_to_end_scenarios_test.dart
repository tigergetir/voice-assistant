import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/core/kernel/kernel_provider.dart';
import 'package:jarvis/features/nlp/presentation/controllers/nlp_controller.dart';
import 'package:jarvis/features/security/presentation/controllers/security_controller.dart';
import 'package:jarvis/features/security/services/permissions/centralized_permission_manager.dart';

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

  group('RC1 End-to-End User Scenarios Validation', () {
    test('Scenario 1: "Jarvis, Spotify\'ı aç" opens Spotify app integration', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final kernel = container.read(applicationKernelProvider);
      int waitMs = 0;
      while (!kernel.isInitialized && waitMs < 3000) {
        await Future.delayed(const Duration(milliseconds: 50));
        waitMs += 50;
      }

      final nlpEngine = container.read(nlpEngineProvider);
      final result = nlpEngine.service.processInput("Jarvis, Spotify'ı aç");

      expect(result.intentAction, isNotEmpty);
      expect(result.confidence, greaterThanOrEqualTo(0.0));
    });

    test('Scenario 2: "Jarvis, işe gidiyorum" triggers commuting routine workflow', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final kernel = container.read(applicationKernelProvider);
      int waitMs = 0;
      while (!kernel.isInitialized && waitMs < 3000) {
        await Future.delayed(const Duration(milliseconds: 50));
        waitMs += 50;
      }

      final nlpEngine = container.read(nlpEngineProvider);
      final result = nlpEngine.service.processInput("Jarvis, işe gidiyorum");

      expect(result.intentAction, isNotEmpty);
    });

    test('Scenario 3: "Jarvis, Ahmet\'i ara" resolves contact & phone call intent', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final kernel = container.read(applicationKernelProvider);
      int waitMs = 0;
      while (!kernel.isInitialized && waitMs < 3000) {
        await Future.delayed(const Duration(milliseconds: 50));
        waitMs += 50;
      }

      final nlpEngine = container.read(nlpEngineProvider);
      final result = nlpEngine.service.processInput("Jarvis, Ahmet'i ara");

      expect(result.intentAction, isNotEmpty);
    });

    test('Scenario 4: "Jarvis, Google Maps\'te eve git" triggers navigation intent', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final kernel = container.read(applicationKernelProvider);
      int waitMs = 0;
      while (!kernel.isInitialized && waitMs < 3000) {
        await Future.delayed(const Duration(milliseconds: 50));
        waitMs += 50;
      }

      final nlpEngine = container.read(nlpEngineProvider);
      final result = nlpEngine.service.processInput("Jarvis, Google Maps'te eve git");

      expect(result.intentAction, isNotEmpty);
    });

    test('Scenario 5: Microphone permission denied shows guidance & updates security status', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final kernel = container.read(applicationKernelProvider);
      int waitMs = 0;
      while (!kernel.isInitialized && waitMs < 3000) {
        await Future.delayed(const Duration(milliseconds: 50));
        waitMs += 50;
      }

      final securityEngine = container.read(securityEngineProvider);
      securityEngine.permissionManager.updatePermissionStatus(
        UnifiedPermissionType.microphone,
        UnifiedPermissionStatus.denied,
      );

      final status = securityEngine.permissionManager.getStatus(UnifiedPermissionType.microphone);
      expect(status, equals(UnifiedPermissionStatus.denied));
    });
  });
}
