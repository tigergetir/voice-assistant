import '../../../core/utils/logger/app_logger.dart';
import '../models/capability_status.dart';
import '../registry/capability_registry.dart';

class CapabilityDiscoveryService {
  final CapabilityRegistry registry;

  CapabilityDiscoveryService(this.registry);

  Future<Map<String, CapabilityStatus>> discoverCapabilities() async {
    final statusMap = <String, CapabilityStatus>{};
    AppLogger.info('CapabilityDiscoveryService starting platform capability scan...');

    for (final capability in registry.registeredCapabilities) {
      final id = capability.model.id;

      if (!capability.model.enabled) {
        statusMap[id] = CapabilityStatus.disabled;
        continue;
      }

      final isAvail = await capability.isAvailable();
      if (!isAvail) {
        statusMap[id] = CapabilityStatus.unavailable;
        continue;
      }

      final hasPermission = await capability.checkPermission();
      if (!hasPermission) {
        statusMap[id] = CapabilityStatus.permissionRequired;
        continue;
      }

      statusMap[id] = CapabilityStatus.available;
    }

    AppLogger.info('CapabilityDiscoveryService scan complete. Analyzed ${statusMap.length} capabilities.');
    return statusMap;
  }
}
