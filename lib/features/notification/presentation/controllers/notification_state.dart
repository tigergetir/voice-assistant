import 'package:equatable/equatable.dart';
import '../../domain/entities/jarvis_notification.dart';
import '../../domain/entities/notification_stats.dart';

class NotificationState extends Equatable {
  final JarvisNotification? lastNotification;
  final List<JarvisNotification> notifications;
  final NotificationStats stats;
  final bool isListenerActive;
  final bool isLoading;
  final String? lastQuery;
  final String? responseText;

  const NotificationState({
    this.lastNotification,
    this.notifications = const [],
    this.stats = const NotificationStats(totalCached: 0, unreadCount: 0, appBreakdown: {}),
    this.isListenerActive = true,
    this.isLoading = false,
    this.lastQuery,
    this.responseText,
  });

  NotificationState copyWith({
    JarvisNotification? lastNotification,
    List<JarvisNotification>? notifications,
    NotificationStats? stats,
    bool? isListenerActive,
    bool? isLoading,
    String? lastQuery,
    String? responseText,
  }) {
    return NotificationState(
      lastNotification: lastNotification ?? this.lastNotification,
      notifications: notifications ?? this.notifications,
      stats: stats ?? this.stats,
      isListenerActive: isListenerActive ?? this.isListenerActive,
      isLoading: isLoading ?? this.isLoading,
      lastQuery: lastQuery ?? this.lastQuery,
      responseText: responseText ?? this.responseText,
    );
  }

  @override
  List<Object?> get props => [
        lastNotification,
        notifications,
        stats,
        isListenerActive,
        isLoading,
        lastQuery,
        responseText,
      ];
}
