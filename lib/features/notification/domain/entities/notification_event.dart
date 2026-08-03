import 'package:equatable/equatable.dart';
import 'jarvis_notification.dart';
import 'notification_event_type.dart';

class NotificationEvent extends Equatable {
  final NotificationEventType type;
  final JarvisNotification notification;
  final DateTime timestamp;

  const NotificationEvent({
    required this.type,
    required this.notification,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [type, notification, timestamp];
}
