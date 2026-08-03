import '../../../core/bus/event_bus.dart';
import '../../../core/engine/base_engine.dart';
import '../../../core/events/jarvis_event.dart';
import '../../../core/events/jarvis_event_type.dart';
import '../../../core/utils/logger/app_logger.dart';
import '../handlers/base_permission_handler.dart';
import '../handlers/permission_handlers.dart';
import '../models/jarvis_permission.dart';
import '../models/jarvis_permission_status.dart';
import '../repository/permission_repository.dart';
import 'permission_request_queue.dart';

class PermissionEngine extends BaseEngine {
  final PermissionRepository repository;
  final EventBus? eventBus;

  final Map<JarvisPermission, BasePermissionHandler> _handlers = {};
  late final PermissionRequestQueue _requestQueue;

  PermissionEngine({
    PermissionRepository? repository,
    this.eventBus,
  })  : repository = repository ?? PermissionRepository(),
        super(id: 'engine_permission', name: 'Permission Engine') {
    _requestQueue = PermissionRequestQueue(requestPermission);
    _registerDefaultHandlers();
  }

  void _registerDefaultHandlers() {
    registerHandler(MicrophonePermissionHandler());
    registerHandler(CameraPermissionHandler());
    registerHandler(ContactsPermissionHandler());
    registerHandler(PhonePermissionHandler());
    registerHandler(SmsPermissionHandler());
    registerHandler(NotificationPermissionHandler());
    registerHandler(LocationPermissionHandler());
    registerHandler(BluetoothPermissionHandler());
    registerHandler(StoragePermissionHandler());
    registerHandler(CalendarPermissionHandler());
    registerHandler(AlarmPermissionHandler());
    registerHandler(BatteryOptimizationPermissionHandler());
    registerHandler(ForegroundServicePermissionHandler());
  }

  void registerHandler(BasePermissionHandler handler) {
    _handlers[handler.permission] = handler;
  }

  @override
  Future<void> onInitialize() async {
    await checkAllPermissions();
    AppLogger.info('PermissionEngine initialized with ${_handlers.length} registered handlers.');
  }

  Future<JarvisPermissionStatus> checkPermission(JarvisPermission permission) async {
    final handler = _handlers[permission];
    if (handler == null) {
      AppLogger.warning('No handler registered for permission: ${permission.code}');
      return JarvisPermissionStatus.unknown;
    }

    final status = await handler.checkStatus();
    repository.updateStatus(permission, status);
    return status;
  }

  Future<Map<JarvisPermission, JarvisPermissionStatus>> checkAllPermissions() async {
    final results = <JarvisPermission, JarvisPermissionStatus>{};
    for (final perm in JarvisPermission.values) {
      results[perm] = await checkPermission(perm);
    }
    return results;
  }

  Future<JarvisPermissionStatus> requestPermission(JarvisPermission permission) async {
    final handler = _handlers[permission];
    if (handler == null) {
      return JarvisPermissionStatus.unknown;
    }

    eventBus?.publish(
      JarvisEvent(
        sourceEngine: 'PERMISSION_ENGINE',
        eventType: JarvisEventType.permissionRequested,
        payload: {'permission': permission.code},
      ),
    );

    final newStatus = await handler.requestPermission();
    repository.updateStatus(permission, newStatus);

    // Event Bus Notification
    JarvisEventType eventType = JarvisEventType.permissionChanged;
    if (newStatus == JarvisPermissionStatus.granted) {
      eventType = JarvisEventType.permissionGranted;
    } else if (newStatus == JarvisPermissionStatus.permanentlyDenied) {
      eventType = JarvisEventType.permissionPermanentlyDenied;
    } else if (newStatus == JarvisPermissionStatus.denied) {
      eventType = JarvisEventType.permissionDenied;
    }

    eventBus?.publish(
      JarvisEvent(
        sourceEngine: 'PERMISSION_ENGINE',
        eventType: eventType,
        payload: {'permission': permission.code, 'status': newStatus.code},
      ),
    );

    return newStatus;
  }

  Future<Map<JarvisPermission, JarvisPermissionStatus>> requestMultiplePermissions(
    List<JarvisPermission> permissions,
  ) async {
    final results = await _requestQueue.processQueue(permissions);
    return results;
  }

  Future<bool> openSettings(JarvisPermission permission) async {
    final handler = _handlers[permission];
    if (handler != null) {
      return await handler.openSettings();
    }
    return false;
  }
}
