import 'package:equatable/equatable.dart';

class NotificationQueryPayload extends Equatable {
  final String? targetAppName;
  final String? queryText;
  final bool? unreadOnly;
  final int? limit;
  final bool todayOnly;

  const NotificationQueryPayload({
    this.targetAppName,
    this.queryText,
    this.unreadOnly,
    this.limit,
    this.todayOnly = false,
  });

  @override
  List<Object?> get props => [
        targetAppName,
        queryText,
        unreadOnly,
        limit,
        todayOnly,
      ];
}
