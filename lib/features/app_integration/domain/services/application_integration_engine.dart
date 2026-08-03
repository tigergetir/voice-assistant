import '../../../../core/engine/base_engine.dart';
import 'application_integration_engine_service.dart';

class ApplicationIntegrationEngine extends BaseEngine {
  final AppIntegrationEngineService service;

  ApplicationIntegrationEngine(this.service)
      : super(
          id: 'engine_app_integration',
          name: 'Application Integration Engine',
        );

  @override
  Future<void> onInitialize() async {
    await service.init();
  }

  @override
  Future<void> onDispose() async {
    await service.dispose();
  }
}
