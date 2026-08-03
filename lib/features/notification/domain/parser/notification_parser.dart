import '../entities/notification_query_payload.dart';

abstract final class NotificationParser {
  /// Parses raw command text into NotificationQueryPayload
  static NotificationQueryPayload parseCommand(String rawCommand) {
    if (rawCommand.trim().isEmpty) {
      return const NotificationQueryPayload(limit: 1);
    }

    final lower = rawCommand.toLowerCase().trim();

    String? targetAppName;
    int? limit;
    bool? unreadOnly;
    bool todayOnly = false;

    // App detection
    if (lower.contains('whatsapp')) {
      targetAppName = 'WhatsApp';
    } else if (lower.contains('telegram')) {
      targetAppName = 'Telegram';
    } else if (lower.contains('instagram')) {
      targetAppName = 'Instagram';
    } else if (lower.contains('twitter') || lower.contains(' x ')) {
      targetAppName = 'Twitter';
    } else if (lower.contains('facebook')) {
      targetAppName = 'Facebook';
    } else if (lower.contains('gmail') || lower.contains('eposta') || lower.contains('e-posta')) {
      targetAppName = 'Gmail';
    }

    // Unread detection
    if (lower.contains('okunmamış') || lower.contains('okunmayan') || lower.contains('yeni')) {
      unreadOnly = true;
    }

    // Time filter
    if (lower.contains('bugün') || lower.contains('bugünkü')) {
      todayOnly = true;
    }

    // Limit detection
    if (lower.contains('son 10') || lower.contains('10 bildirim')) {
      limit = 10;
    } else if (lower.contains('son 5') || lower.contains('5 bildirim')) {
      limit = 5;
    } else if (lower.contains('son bildirim') || lower.contains('son bildirimi')) {
      limit = 1;
    }

    return NotificationQueryPayload(
      targetAppName: targetAppName,
      unreadOnly: unreadOnly,
      limit: limit,
      todayOnly: todayOnly,
    );
  }
}
