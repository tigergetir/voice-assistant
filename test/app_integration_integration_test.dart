import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/features/app_integration/domain/services/application_integration_engine.dart';
import 'package:jarvis/features/app_integration/domain/services/application_integration_engine_service.dart';
import 'package:jarvis/features/app_integration/domain/registry/app_registry.dart';
import 'package:jarvis/features/app_integration/domain/services/share_engine_service.dart';

void main() {
  test('AppIntegration Engine registers into ApplicationKernel boot sequence', () async {
    ApplicationKernel.resetForTesting();
    final kernel = ApplicationKernel();

    final registry = AppRegistry();
    final shareEngine = ShareEngineService(kernel.eventBus);
    final service = AppIntegrationEngineService(registry, shareEngine, kernel.eventBus);
    final appEngine = ApplicationIntegrationEngine(service);

    kernel.registerEngine(appEngine);
    await kernel.boot();

    expect(kernel.isInitialized, isTrue);
    final fetchedEngine = kernel.registry.getEngine<ApplicationIntegrationEngine>('engine_app_integration');
    expect(fetchedEngine, isNotNull);
    expect(fetchedEngine!.id, equals('engine_app_integration'));

    await kernel.shutdown();
  });
}
