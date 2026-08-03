import 'dart:async';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../../core/base/base_service.dart';
import '../../../core/bus/event_bus.dart';
import '../../../core/events/jarvis_event.dart';
import '../../../core/events/jarvis_event_type.dart';
import '../../../core/utils/logger/app_logger.dart';

@pragma('vm:entry-point')
void onStartBackgroundService(ServiceInstance service) async {
  if (service is AndroidServiceInstance) {
    service.on('setAsForeground').listen((event) {
      service.setAsForegroundService();
    });

    service.on('setAsBackground').listen((event) {
      service.setAsBackgroundService();
    });

    service.setForegroundNotificationInfo(
      title: 'JARVIS',
      content: 'JARVIS arka planda çalışıyor.',
    );
  }

  service.on('stopService').listen((event) {
    service.stopSelf();
  });

  // Background loop execution ticker
  Timer.periodic(const Duration(seconds: 15), (timer) async {
    if (service is AndroidServiceInstance) {
      if (await service.isForegroundService()) {
        service.setForegroundNotificationInfo(
          title: 'JARVIS',
          content: 'JARVIS arka planda çalışıyor.',
        );
      }
    }
    service.invoke('update', {'timestamp': DateTime.now().toIso8601String()});
  });
}
 
class JarvisBackgroundService extends BaseService {
  final FlutterBackgroundService _service = FlutterBackgroundService();
  final EventBus? _eventBus;

  JarvisBackgroundService([this._eventBus]);

  @override
  Future<void> onInit() async {
    await configureService();
  }

  Future<void> configureService() async {
    try {
      final FlutterLocalNotificationsPlugin notificationsPlugin = FlutterLocalNotificationsPlugin();
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'jarvis_background_channel',
        'JARVIS Arka Plan Servisi',
        description: 'JARVIS sesli asistan arka plan servisi bildirimi',
        importance: Importance.low,
      );

      await notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);

      await _service.configure(
        androidConfiguration: AndroidConfiguration(
          onStart: onStartBackgroundService,
          autoStart: false,
          isForegroundMode: true,
          notificationChannelId: 'jarvis_background_channel',
          initialNotificationTitle: 'JARVIS',
          initialNotificationContent: 'JARVIS arka planda çalışıyor.',
          foregroundServiceNotificationId: 888,
        ),
        iosConfiguration: IosConfiguration(
          autoStart: false,
          onForeground: onStartBackgroundService,
          onBackground: (ServiceInstance service) async => true,
        ),
      );
      AppLogger.info('JarvisBackgroundService configured successfully.');
    } catch (e, stackTrace) {
      AppLogger.error('Failed configuring JarvisBackgroundService', e, stackTrace);
    }
  }

  Future<bool> startService() async {
    try {
      final isRunning = await _service.isRunning();
      if (!isRunning) {
        final started = await _service.startService();
        AppLogger.info('Background Service started: $started');

        _eventBus?.publish(
          JarvisEvent(
            sourceEngine: 'BACKGROUND_ENGINE',
            eventType: JarvisEventType.serviceStarted,
            payload: {'status': 'RUNNING'},
          ),
        );
        return started;
      }
      return true;
    } catch (e, stackTrace) {
      AppLogger.error('Failed starting Background Service', e, stackTrace);
      _eventBus?.publish(
        JarvisEvent(
          sourceEngine: 'BACKGROUND_ENGINE',
          eventType: JarvisEventType.serviceError,
          payload: {'error': e.toString()},
        ),
      );
      return false;
    }
  }

  Future<bool> stopService() async {
    try {
      final isRunning = await _service.isRunning();
      if (isRunning) {
        _service.invoke('stopService');
        AppLogger.info('Background Service stop requested.');

        _eventBus?.publish(
          JarvisEvent(
            sourceEngine: 'BACKGROUND_ENGINE',
            eventType: JarvisEventType.serviceStopped,
            payload: {'status': 'STOPPED'},
          ),
        );
      }
      return true;
    } catch (e, stackTrace) {
      AppLogger.error('Failed stopping Background Service', e, stackTrace);
      return false;
    }
  }

  Future<bool> isServiceRunning() async {
    return await _service.isRunning();
  }
}
