import 'package:equatable/equatable.dart';

class NotificationStats extends Equatable {
  final int totalCached;
  final int unreadCount;
  final Map<String, int> appBreakdown;

  const NotificationStats({
    required this.totalCached,
    required this.unreadCount,
    required this.appBreakdown,
  });

  @override
  List<Object?> get props => [totalCached, unreadCount, appBreakdown];
}
