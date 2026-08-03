import '../entities/jarvis_notification.dart';
import '../entities/notification_stats.dart';

abstract class NotificationRepository {
  Future<void> addNotification(JarvisNotification notification);
  Future<void> removeNotification(String id);
  Future<void> markAsRead(String id);
  Future<List<JarvisNotification>> getNotifications({
    String? appName,
    bool? unreadOnly,
    int? limit,
    bool todayOnly = false,
  });
  Future<JarvisNotification?> getLatestNotification({String? appName});
  Future<NotificationStats> getStats();
  Future<void> clearAll();
}
