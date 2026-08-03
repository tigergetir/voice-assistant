import 'dart:async';
import '../../../../core/utils/logger/app_logger.dart';
import '../entities/jarvis_notification.dart';
import '../entities/notification_event.dart';
import '../entities/notification_event_type.dart';
import '../entities/notification_stats.dart';
import '../parser/notification_parser.dart';
import '../platform/notification_platform_service.dart';
import '../repository/notification_repository.dart';

class NotificationEngineService {
  final NotificationRepository repository;
  final NotificationPlatformService platformService;
  StreamSubscription<NotificationEvent>? _subscription;

  NotificationEngineService({
    required this.repository,
    required this.platformService,
  });

  Future<void> init() async {
    _subscription = platformService.eventStream.listen(_handleNativeEvent);
    AppLogger.info('NotificationEngineService initialized and listening to platform events.');
  }

  void _handleNativeEvent(NotificationEvent event) async {
    switch (event.type) {
      case NotificationEventType.received:
      case NotificationEventType.updated:
        await repository.addNotification(event.notification);
        break;
      case NotificationEventType.removed:
        await repository.removeNotification(event.notification.id);
        break;
      case NotificationEventType.read:
        await repository.markAsRead(event.notification.id);
        break;
      case NotificationEventType.clicked:
        await repository.markAsRead(event.notification.id);
        break;
    }
  }

  /// Injects a notification manually (useful for testing and background events)
  Future<void> addNotification(JarvisNotification notification) async {
    await repository.addNotification(notification);
  }

  /// Processes user voice / text command for notifications
  Future<String> processNotificationCommand(String commandText) async {
    final payload = NotificationParser.parseCommand(commandText);

    final notifications = await repository.getNotifications(
      appName: payload.targetAppName,
      unreadOnly: payload.unreadOnly,
      limit: payload.limit,
      todayOnly: payload.todayOnly,
    );

    if (notifications.isEmpty) {
      if (payload.targetAppName != null) {
        return '${payload.targetAppName} uygulamasına ait bildirim bulunmamaktadır.';
      } else if (payload.unreadOnly == true) {
        return 'Okunmamış bildiriminiz bulunmuyor.';
      } else if (payload.todayOnly) {
        return 'Bugün alınmış bildirim bulunmuyor.';
      }
      return 'Herhangi bir bildirim bulunamadı.';
    }

    // Mark retrieved notifications as read
    for (final n in notifications) {
      await repository.markAsRead(n.id);
    }

    if (notifications.length == 1) {
      final n = notifications.first;
      final bodyText = (n.bigText?.isNotEmpty ?? false) ? n.bigText! : n.text;
      return '${n.applicationName} uygulamasından bildirim: ${n.title}. $bodyText';
    }

    final appHeader = payload.targetAppName != null ? '${payload.targetAppName} uygulamasına ait ' : '';
    final count = notifications.length;
    final buffer = StringBuffer('$appHeader$count adet bildiriminiz var:\n');

    for (var i = 0; i < notifications.length; i++) {
      final n = notifications[i];
      final bodyText = (n.bigText?.isNotEmpty ?? false) ? n.bigText! : n.text;
      buffer.write('${i + 1}) [${n.applicationName}] ${n.title}: $bodyText\n');
    }

    return buffer.toString().trim();
  }

  Future<List<JarvisNotification>> getNotifications({
    String? appName,
    bool? unreadOnly,
    int? limit,
    bool todayOnly = false,
  }) async {
    return await repository.getNotifications(
      appName: appName,
      unreadOnly: unreadOnly,
      limit: limit,
      todayOnly: todayOnly,
    );
  }

  Future<JarvisNotification?> getLatestNotification({String? appName}) async {
    return await repository.getLatestNotification(appName: appName);
  }

  Future<NotificationStats> getStats() async {
    return await repository.getStats();
  }

  Future<bool> isListenerEnabled() async {
    return await platformService.isListenerEnabled();
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    platformService.dispose();
  }
}
