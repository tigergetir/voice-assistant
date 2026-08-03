import '../../domain/entities/jarvis_notification.dart';
import '../../domain/entities/notification_stats.dart';
import '../../domain/repository/notification_repository.dart';
import '../../../../core/utils/logger/app_logger.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  static const int maxCacheCapacity = 500;
  final List<JarvisNotification> _notifications = [];

  @override
  Future<void> addNotification(JarvisNotification notification) async {
    // Check if notification already exists by id
    final index = _notifications.indexWhere((n) => n.id == notification.id);
    if (index != -1) {
      _notifications[index] = notification;
    } else {
      _notifications.insert(0, notification);
    }

    // Auto-prune cache to maintain maximum 500 entries
    if (_notifications.length > maxCacheCapacity) {
      final prunedCount = _notifications.length - maxCacheCapacity;
      _notifications.removeRange(maxCacheCapacity, _notifications.length);
      AppLogger.info('NotificationRepository auto-pruned $prunedCount oldest entries (Max 500 maintained).');
    }

    AppLogger.info(
      'Notification Cached: App="${notification.applicationName}", Title="${notification.title}", ID=${notification.id}',
    );
  }

  @override
  Future<void> removeNotification(String id) async {
    _notifications.removeWhere((n) => n.id == id);
    AppLogger.info('Notification removed from cache: ID=$id');
  }

  @override
  Future<void> markAsRead(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
  }

  @override
  Future<List<JarvisNotification>> getNotifications({
    String? appName,
    bool? unreadOnly,
    int? limit,
    bool todayOnly = false,
  }) async {
    Iterable<JarvisNotification> filtered = _notifications;

    if (appName != null && appName.trim().isNotEmpty) {
      final normApp = appName.toLowerCase().trim();
      filtered = filtered.where((n) {
        return n.applicationName.toLowerCase().contains(normApp) ||
            n.packageName.toLowerCase().contains(normApp);
      });
    }

    if (unreadOnly == true) {
      filtered = filtered.where((n) => !n.isRead);
    }

    if (todayOnly) {
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      filtered = filtered.where((n) => n.timestamp.isAfter(todayStart));
    }

    var resultList = filtered.toList();

    if (limit != null && limit > 0 && resultList.length > limit) {
      resultList = resultList.take(limit).toList();
    }

    return List.unmodifiable(resultList);
  }

  @override
  Future<JarvisNotification?> getLatestNotification({String? appName}) async {
    final list = await getNotifications(appName: appName, limit: 1);
    return list.isNotEmpty ? list.first : null;
  }

  @override
  Future<NotificationStats> getStats() async {
    final total = _notifications.length;
    final unread = _notifications.where((n) => !n.isRead).length;

    final Map<String, int> appCounts = {};
    for (final n in _notifications) {
      final key = n.applicationName.isNotEmpty ? n.applicationName : n.packageName;
      appCounts[key] = (appCounts[key] ?? 0) + 1;
    }

    return NotificationStats(
      totalCached: total,
      unreadCount: unread,
      appBreakdown: Map.unmodifiable(appCounts),
    );
  }

  @override
  Future<void> clearAll() async {
    _notifications.clear();
  }
}
