import '../../../core/utils/logger/app_logger.dart';
import '../domain/base_capability.dart';
import '../handlers/capability_handlers.dart';

class CapabilityRegistry {
  final Map<String, BaseCapability> _capabilities = {};

  List<BaseCapability> get registeredCapabilities => List.unmodifiable(_capabilities.values);

  CapabilityRegistry() {
    _registerDefaults();
  }

  void _registerDefaults() {
    register(OpenAppCapability());
    register(CallCapability());
    register(SMSCapability());
    register(CameraCapability());
    register(NotificationCapability());
    register(AlarmCapability());
    register(CalendarCapability());
    register(MediaCapability());
    register(BrowserCapability());
    register(FileCapability());
    register(FlashlightCapability());
  }

  void register(BaseCapability capability) {
    _capabilities[capability.model.id] = capability;
    AppLogger.info('CapabilityRegistry registered capability: ${capability.model.name} (${capability.model.id})');
  }

  void unregister(String id) {
    _capabilities.remove(id);
    AppLogger.info('CapabilityRegistry unregistered capability: $id');
  }

  BaseCapability? getCapability(String id) => _capabilities[id];
}
