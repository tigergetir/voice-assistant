import '../kernel/application_kernel.dart';
import 'health_state.dart';

class HealthMonitor {
  final ApplicationKernel _kernel;

  HealthMonitor(this._kernel);

  HealthState checkOverallHealth() {
    final engines = _kernel.registry.registeredEngines;
    if (engines.isEmpty) return HealthState.unknown;

    bool hasCritical = false;
    bool hasWarning = false;

    for (final engine in engines) {
      final health = engine.getHealth();
      if (health == HealthState.critical) hasCritical = true;
      if (health == HealthState.warning) hasWarning = true;
    }

    if (hasCritical) return HealthState.critical;
    if (hasWarning) return HealthState.warning;
    return HealthState.healthy;
  }
}
