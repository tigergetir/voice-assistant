import 'package:equatable/equatable.dart';

class JarvisNotification extends Equatable {
  final String id;
  final String packageName;
  final String applicationName;
  final String title;
  final String text;
  final String? bigText;
  final String? category;
  final int priority;
  final DateTime timestamp;
  final bool isOngoing;
  final bool isClearable;
  final bool isSilent;
  final String? groupKey;
  final String? conversationId;
  final bool isRead;

  const JarvisNotification({
    required this.id,
    required this.packageName,
    required this.applicationName,
    required this.title,
    required this.text,
    this.bigText,
    this.category,
    this.priority = 0,
    required this.timestamp,
    this.isOngoing = false,
    this.isClearable = true,
    this.isSilent = false,
    this.groupKey,
    this.conversationId,
    this.isRead = false,
  });

  JarvisNotification copyWith({
    String? id,
    String? packageName,
    String? applicationName,
    String? title,
    String? text,
    String? bigText,
    String? category,
    int? priority,
    DateTime? timestamp,
    bool? isOngoing,
    bool? isClearable,
    bool? isSilent,
    String? groupKey,
    String? conversationId,
    bool? isRead,
  }) {
    return JarvisNotification(
      id: id ?? this.id,
      packageName: packageName ?? this.packageName,
      applicationName: applicationName ?? this.applicationName,
      title: title ?? this.title,
      text: text ?? this.text,
      bigText: bigText ?? this.bigText,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      timestamp: timestamp ?? this.timestamp,
      isOngoing: isOngoing ?? this.isOngoing,
      isClearable: isClearable ?? this.isClearable,
      isSilent: isSilent ?? this.isSilent,
      groupKey: groupKey ?? this.groupKey,
      conversationId: conversationId ?? this.conversationId,
      isRead: isRead ?? this.isRead,
    );
  }

  @override
  List<Object?> get props => [
        id,
        packageName,
        applicationName,
        title,
        text,
        bigText,
        category,
        priority,
        timestamp,
        isOngoing,
        isClearable,
        isSilent,
        groupKey,
        conversationId,
        isRead,
      ];
}
