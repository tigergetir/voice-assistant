import 'package:jarvis/core/engine/base_engine.dart';
import 'package:jarvis/core/kernel/application_kernel.dart';
import 'package:jarvis/core/lifecycle/engine_lifecycle_state.dart';
import 'package:jarvis/features/developer/data/models/engine_health_model.dart';

class HealthCheckService {
  final ApplicationKernel _kernel;

  HealthCheckService(this._kernel);

  List<EngineHealthModel> checkAllEngines() {
    final engines = _kernel.registry.registeredEngines;
    final List<EngineHealthModel> healthList = [];

    for (final engine in engines) {
      healthList.add(_evaluateEngineHealth(engine));
    }

    return healthList;
  }

  EngineHealthModel _evaluateEngineHealth(BaseEngine engine) {
    EngineHealthStatus status;
    String details;

    switch (engine.state) {
      case EngineLifecycleState.running:
      case EngineLifecycleState.ready:
        status = EngineHealthStatus.ok;
        details = 'Motor sorunsuz çalışıyor (${engine.state.name})';
        break;
      case EngineLifecycleState.created:
      case EngineLifecycleState.initializing:
      case EngineLifecycleState.paused:
      case EngineLifecycleState.stopped:
        status = EngineHealthStatus.warning;
        details = 'Motor beklemede veya pasif (${engine.state.name})';
        break;
      case EngineLifecycleState.disposed:
      case EngineLifecycleState.error:
        status = EngineHealthStatus.critical;
        details = 'Motor hata verdi veya kapatıldı (${engine.state.name})';
        break;
    }

    return EngineHealthModel(
      engineId: engine.id,
      engineName: engine.name,
      status: status,
      details: details,
      lastCheckTime: DateTime.now(),
    );
  }
}
