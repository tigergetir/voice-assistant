import '../../domain/entities/jarvis_notification.dart';

class NotificationModel {
  final String id;
  final String packageName;
  final String applicationName;
  final String title;
  final String text;
  final String? bigText;
  final String? category;
  final int priority;
  final String timestampIso;
  final bool isOngoing;
  final bool isClearable;
  final bool isSilent;
  final String? groupKey;
  final String? conversationId;
  final bool isRead;

  const NotificationModel({
    required this.id,
    required this.packageName,
    required this.applicationName,
    required this.title,
    required this.text,
    this.bigText,
    this.category,
    required this.priority,
    required this.timestampIso,
    required this.isOngoing,
    required this.isClearable,
    required this.isSilent,
    this.groupKey,
    this.conversationId,
    required this.isRead,
  });

  factory NotificationModel.fromEntity(JarvisNotification entity) {
    return NotificationModel(
      id: entity.id,
      packageName: entity.packageName,
      applicationName: entity.applicationName,
      title: entity.title,
      text: entity.text,
      bigText: entity.bigText,
      category: entity.category,
      priority: entity.priority,
      timestampIso: entity.timestamp.toIso8601String(),
      isOngoing: entity.isOngoing,
      isClearable: entity.isClearable,
      isSilent: entity.isSilent,
      groupKey: entity.groupKey,
      conversationId: entity.conversationId,
      isRead: entity.isRead,
    );
  }

  JarvisNotification toEntity() {
    return JarvisNotification(
      id: id,
      packageName: packageName,
      applicationName: applicationName,
      title: title,
      text: text,
      bigText: bigText,
      category: category,
      priority: priority,
      timestamp: DateTime.tryParse(timestampIso) ?? DateTime.now(),
      isOngoing: isOngoing,
      isClearable: isClearable,
      isSilent: isSilent,
      groupKey: groupKey,
      conversationId: conversationId,
      isRead: isRead,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'packageName': packageName,
      'applicationName': applicationName,
      'title': title,
      'text': text,
      'bigText': bigText,
      'category': category,
      'priority': priority,
      'timestampIso': timestampIso,
      'isOngoing': isOngoing,
      'isClearable': isClearable,
      'isSilent': isSilent,
      'groupKey': groupKey,
      'conversationId': conversationId,
      'isRead': isRead,
    };
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String? ?? '',
      packageName: json['packageName'] as String? ?? '',
      applicationName: json['applicationName'] as String? ?? '',
      title: json['title'] as String? ?? '',
      text: json['text'] as String? ?? '',
      bigText: json['bigText'] as String?,
      category: json['category'] as String?,
      priority: json['priority'] as int? ?? 0,
      timestampIso: json['timestampIso'] as String? ?? DateTime.now().toIso8601String(),
      isOngoing: json['isOngoing'] as bool? ?? false,
      isClearable: json['isClearable'] as bool? ?? true,
      isSilent: json['isSilent'] as bool? ?? false,
      groupKey: json['groupKey'] as String?,
      conversationId: json['conversationId'] as String?,
      isRead: json['isRead'] as bool? ?? false,
    );
  }
}
