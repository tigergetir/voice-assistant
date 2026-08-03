import '../../../core/bus/event_bus.dart';
import '../../../core/engine/base_engine.dart';
import '../../../core/events/jarvis_event.dart';
import '../../../core/events/jarvis_event_type.dart';
import '../../../core/utils/logger/app_logger.dart';
import '../domain/base_capability.dart';
import '../models/capability_model.dart';
import '../models/capability_result_model.dart';
import '../models/capability_status.dart';
import '../registry/capability_registry.dart';
import '../repository/capability_repository.dart';
import 'capability_discovery_service.dart';

class CapabilityEngine extends BaseEngine {
  final CapabilityRegistry registry;
  final CapabilityRepository repository;
  final EventBus? eventBus;

  late final CapabilityDiscoveryService _discoveryService;

  CapabilityEngine({
    CapabilityRegistry? registry,
    CapabilityRepository? repository,
    this.eventBus,
  })  : registry = registry ?? CapabilityRegistry(),
        repository = repository ?? CapabilityRepository(),
        super(id: 'engine_capability', name: 'Capability Engine') {
    _discoveryService = CapabilityDiscoveryService(this.registry);
    _syncRepository();
  }

  void _syncRepository() {
    for (final cap in registry.registeredCapabilities) {
      repository.updateModel(cap.model);
    }
  }

  @override
  Future<void> onInitialize() async {
    for (final cap in registry.registeredCapabilities) {
      await cap.initialize();
    }
    await discoverCapabilities();
    AppLogger.info('CapabilityEngine initialized with ${registry.registeredCapabilities.length} capabilities.');
  }

  Future<Map<String, CapabilityStatus>> discoverCapabilities() async {
    final statusMap = await _discoveryService.discoverCapabilities();
    repository.updateAllStatuses(statusMap);
    return statusMap;
  }

  void registerCapability(BaseCapability capability) {
    registry.register(capability);
    repository.updateModel(capability.model);
    eventBus?.publish(
      JarvisEvent(
        sourceEngine: 'CAPABILITY_ENGINE',
        eventType: JarvisEventType.capabilityRegistered,
        payload: {'capabilityId': capability.model.id, 'name': capability.model.name},
      ),
    );
  }

  void unregisterCapability(String id) {
    registry.unregister(id);
  }

  void enableCapability(String id) {
    final cap = registry.getCapability(id);
    if (cap != null) {
      final updated = cap.model.copyWith(enabled: true);
      repository.updateModel(updated);
      repository.updateStatus(id, CapabilityStatus.available);

      eventBus?.publish(
        JarvisEvent(
          sourceEngine: 'CAPABILITY_ENGINE',
          eventType: JarvisEventType.capabilityEnabled,
          payload: {'capabilityId': id},
        ),
      );
    }
  }

  void disableCapability(String id) {
    final cap = registry.getCapability(id);
    if (cap != null) {
      final updated = cap.model.copyWith(enabled: false);
      repository.updateModel(updated);
      repository.updateStatus(id, CapabilityStatus.disabled);

      eventBus?.publish(
        JarvisEvent(
          sourceEngine: 'CAPABILITY_ENGINE',
          eventType: JarvisEventType.capabilityDisabled,
          payload: {'capabilityId': id},
        ),
      );
    }
  }

  Future<CapabilityResultModel> executeCapability(
    String id,
    Map<String, dynamic> params,
  ) async {
    final stopwatch = Stopwatch()..start();
    final cap = registry.getCapability(id);

    if (cap == null) {
      final errorResult = CapabilityResultModel.failure(
        message: 'Yetenek [$id] bulunamadı veya kayıtlı değil.',
      );
      eventBus?.publish(
        JarvisEvent(
          sourceEngine: 'CAPABILITY_ENGINE',
          eventType: JarvisEventType.capabilityFailed,
          payload: {'capabilityId': id, 'error': errorResult.message},
        ),
      );
      return errorResult;
    }

    final model = repository.allModels[id] ?? cap.model;
    if (!model.enabled) {
      return CapabilityResultModel.failure(
        message: 'Yetenek [${model.name}] devre dışı bırakılmış.',
      );
    }

    AppLogger.info('CapabilityEngine executing [${model.name}] with params: $params');
    try {
      final result = await cap.execute(params);
      stopwatch.stop();

      final finalResult = CapabilityResultModel(
        success: result.success,
        message: result.message,
        executionTime: stopwatch.elapsed,
        permissionRequired: result.permissionRequired,
        error: result.error,
        metadata: result.metadata,
      );

      eventBus?.publish(
        JarvisEvent(
          sourceEngine: 'CAPABILITY_ENGINE',
          eventType: result.success
              ? JarvisEventType.capabilityExecuted
              : JarvisEventType.capabilityFailed,
          payload: {
            'capabilityId': id,
            'success': result.success,
            'message': result.message,
            'executionTimeMs': stopwatch.elapsed.inMilliseconds,
          },
        ),
      );

      return finalResult;
    } catch (e, stackTrace) {
      stopwatch.stop();
      AppLogger.error('CapabilityEngine failed executing [$id]', e, stackTrace);

      final failResult = CapabilityResultModel.failure(
        message: 'Yetenek çalıştırma hatası: $e',
        error: e.toString(),
        executionTime: stopwatch.elapsed,
      );

      eventBus?.publish(
        JarvisEvent(
          sourceEngine: 'CAPABILITY_ENGINE',
          eventType: JarvisEventType.capabilityFailed,
          payload: {'capabilityId': id, 'error': e.toString()},
        ),
      );

      return failResult;
    }
  }

  List<CapabilityModel> getCapabilities() {
    return repository.allModels.values.toList();
  }

  CapabilityStatus getCapabilityStatus(String id) {
    return repository.allStatuses[id] ?? CapabilityStatus.unavailable;
  }
}
