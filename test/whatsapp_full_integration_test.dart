import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import 'package:jarvis/features/integrations/whatsapp/domain/services/whatsapp_engine_service.dart';

class MockPlatformLauncher extends PlatformIntentLauncher {
  bool launched = false;
  String? lastUri;

  MockPlatformLauncher();

  @override
  Future<bool> launchUri(String uriString, {String? fallbackUrl}) async {
    launched = true;
    lastUri = uriString;
    return true;
  }

  @override
  Future<bool> launchAppPackage(String packageName, {String? storeUrl}) async {
    launched = true;
    return true;
  }
}

void main() {
  group('Sprint 25 - WhatsApp Integration Pack Full Integration Tests', () {
    late ApplicationKernel kernel;
    late MockPlatformLauncher mockLauncher;
    late WhatsAppEngineService service;

    setUp(() {
      ApplicationKernel.resetForTesting();
      kernel = ApplicationKernel();
      mockLauncher = MockPlatformLauncher();
      service = WhatsAppEngineService(kernel.eventBus, mockLauncher);
    });

    tearDown(() async {
      await kernel.shutdown();
    });

    test('WhatsAppEngineService interacts cleanly with ApplicationKernel EventBus', () async {
      await kernel.boot();
      expect(kernel.isInitialized, isTrue);

      final result = await service.processCommandText("905551234567 numarasıyla WhatsApp sohbeti aç");
      expect(result, isNotNull);
      expect(result.success, isTrue);
      expect(result.actionName, equals('OpenNumberHandler'));
    });
  });
}
