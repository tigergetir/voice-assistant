import 'dart:async';
import 'package:flutter/services.dart';
import '../../../../core/utils/logger/app_logger.dart';
import '../entities/jarvis_notification.dart';
import '../entities/notification_event.dart';
import '../entities/notification_event_type.dart';

abstract class NotificationPlatformService {
  Stream<NotificationEvent> get eventStream;
  Future<bool> isListenerEnabled();
  Future<bool> openListenerSettings();
  void dispose();
}

class NotificationPlatformServiceImpl implements NotificationPlatformService {
  static const MethodChannel _methodChannel =
      MethodChannel('com.jarvis.assistant/notification');
  static const EventChannel _eventChannel =
      EventChannel('com.jarvis.assistant/notification_events');

  final StreamController<NotificationEvent> _controller =
      StreamController<NotificationEvent>.broadcast();
  StreamSubscription? _eventSubscription;

  NotificationPlatformServiceImpl() {
    _initPlatformListener();
  }

  void _initPlatformListener() {
    try {
      _eventSubscription = _eventChannel.receiveBroadcastStream().listen(
        (dynamic event) {
          if (event is Map) {
            final parsedEvent = _parseNativeEvent(Map<String, dynamic>.from(event));
            if (parsedEvent != null) {
              _controller.add(parsedEvent);
            }
          }
        },
        onError: (dynamic error) {
          AppLogger.warning('Notification PlatformChannel error: $error');
        },
      );
    } catch (e) {
      AppLogger.info('Notification EventChannel setup skipped (Desktop / Test environment).');
    }
  }

  NotificationEvent? _parseNativeEvent(Map<String, dynamic> map) {
    try {
      final eventTypeName = map['eventType'] as String? ?? 'received';
      NotificationEventType type = NotificationEventType.received;
      for (final t in NotificationEventType.values) {
        if (t.name.toLowerCase() == eventTypeName.toLowerCase()) {
          type = t;
          break;
        }
      }

      final notification = JarvisNotification(
        id: map['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
        packageName: map['packageName'] as String? ?? 'unknown',
        applicationName: map['applicationName'] as String? ?? 'Bilinmeyen Uygulama',
        title: map['title'] as String? ?? '',
        text: map['text'] as String? ?? '',
        bigText: map['bigText'] as String?,
        category: map['category'] as String?,
        priority: map['priority'] as int? ?? 0,
        timestamp: DateTime.tryParse(map['timestampIso'] as String? ?? '') ?? DateTime.now(),
        isOngoing: map['isOngoing'] as bool? ?? false,
        isClearable: map['isClearable'] as bool? ?? true,
        isSilent: map['isSilent'] as bool? ?? false,
        groupKey: map['groupKey'] as String?,
        conversationId: map['conversationId'] as String?,
        isRead: map['isRead'] as bool? ?? false,
      );

      return NotificationEvent(
        type: type,
        notification: notification,
        timestamp: DateTime.now(),
      );
    } catch (e, stack) {
      AppLogger.error('Failed to parse native notification event', e, stack);
      return null;
    }
  }

  /// Inject mock events during tests or simulation
  void emitMockEvent(NotificationEvent event) {
    _controller.add(event);
  }

  @override
  Stream<NotificationEvent> get eventStream => _controller.stream;

  @override
  Future<bool> isListenerEnabled() async {
    try {
      final bool? enabled = await _methodChannel.invokeMethod<bool>('isListenerEnabled');
      return enabled ?? false;
    } catch (e) {
      return true; // Default true in test/simulation environment
    }
  }

  @override
  Future<bool> openListenerSettings() async {
    try {
      final bool? opened = await _methodChannel.invokeMethod<bool>('openListenerSettings');
      return opened ?? false;
    } catch (e) {
      return false;
    }
  }

  @override
  void dispose() {
    _eventSubscription?.cancel();
    _controller.close();
  }
}
