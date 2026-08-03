import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/core/health/health_state.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/core/kernel/kernel_provider.dart';
import 'package:jarvis/core/lifecycle/engine_lifecycle_state.dart';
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

  test('Full Integration Test: SecurityEngine registers and boots in ApplicationKernel', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final kernel = container.read(applicationKernelProvider);
    
    int waitMs = 0;
    while (!kernel.isInitialized && waitMs < 3000) {
      await Future.delayed(const Duration(milliseconds: 50));
      waitMs += 50;
    }

    expect(kernel.isInitialized, isTrue);

    final securityEngine = container.read(securityEngineProvider);
    expect(securityEngine.state, equals(EngineLifecycleState.running));
    expect(securityEngine.getHealth(), equals(HealthState.healthy));
    expect(kernel.registry.getEngine(securityEngine.id), isNotNull);

    bool sensitiveEventReceived = false;
    kernel.eventBus.onType(JarvisEventType.sensitiveActionExecuted).listen((_) {
      sensitiveEventReceived = true;
    });

    final success = await securityEngine.validateAndExecuteSensitiveAction(
      actionName: 'Delete Workflow',
      requiredPermission: UnifiedPermissionType.files,
      action: () async => true,
    );

    expect(success, isTrue);
    await Future.delayed(const Duration(milliseconds: 50));
    expect(sensitiveEventReceived, isTrue);
  });
}
