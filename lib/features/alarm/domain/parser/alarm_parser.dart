import '../entities/alarm_query_payload.dart';
import '../entities/alarm_repeat_type.dart';

abstract final class AlarmParser {
  /// Parses raw command string into AlarmQueryPayload
  static AlarmQueryPayload parse(String rawCommand) {
    if (rawCommand.trim().isEmpty) {
      return const AlarmQueryPayload(actionType: AlarmActionType.unknown);
    }

    final text = rawCommand.replaceAll('’', "'").trim();
    final lower = text.toLowerCase();

    // 1. Action Type Detection
    AlarmActionType actionType = AlarmActionType.create;

    if (lower.contains('listele') || lower.contains('göster') || lower.contains('hangi alarmlar') || lower.contains('alarmlarım')) {
      actionType = AlarmActionType.list;
    } else if (lower.contains('iptal') || lower.contains('sil')) {
      actionType = AlarmActionType.delete;
    } else if (lower.contains('kapat') || lower.contains('pasif') || lower.contains('etkinleştir') || lower.contains('aç')) {
      actionType = AlarmActionType.toggle;
    }

    if (actionType == AlarmActionType.list) {
      return const AlarmQueryPayload(actionType: AlarmActionType.list);
    }

    // 2. Repetition Detection
    AlarmRepeatType repeatType = AlarmRepeatType.none;
    List<int> daysOfWeek = [];

    if (lower.contains('hafta içi')) {
      repeatType = AlarmRepeatType.weekdays;
      daysOfWeek = const [1, 2, 3, 4, 5];
    } else if (lower.contains('hafta sonu')) {
      repeatType = AlarmRepeatType.weekends;
      daysOfWeek = const [6, 7];
    } else if (lower.contains('her gün') || lower.contains('hergun')) {
      repeatType = AlarmRepeatType.daily;
      daysOfWeek = const [1, 2, 3, 4, 5, 6, 7];
    }

    // 3. Time Extraction (HH:MM or HH.MM)
    int? hour;
    int? minute = 0;

    final formattedTimeRegex = RegExp(r'(\d{1,2})[:.](\d{2})');
    final formattedMatch = formattedTimeRegex.firstMatch(text);

    if (formattedMatch != null) {
      hour = int.tryParse(formattedMatch.group(1)!);
      minute = int.tryParse(formattedMatch.group(2)!);
    } else {
      // Single hour match (e.g. "saat 7'ye", "7'ye", "saat 18")
      final singleHourRegex = RegExp(r'(?:saat\s+)?(\d{1,2})(?:\x27?[ea]|ye|ya)?', caseSensitive: false);
      final matches = singleHourRegex.allMatches(text);

      for (final m in matches) {
        final val = int.tryParse(m.group(1)!);
        if (val != null && val >= 0 && val <= 24) {
          hour = val;
          break;
        }
      }
    }

    if (hour != null) {
      if (lower.contains('akşam') && hour < 12) {
        hour += 12;
      } else if (lower.contains('gece') && hour == 12) {
        hour = 0;
      }
    }

    // 4. Target Date Calculation
    final now = DateTime.now();
    DateTime targetDate = DateTime(now.year, now.month, now.day);

    if (lower.contains('yarın') || lower.contains('yarin')) {
      targetDate = targetDate.add(const Duration(days: 1));
    }

    return AlarmQueryPayload(
      actionType: actionType,
      hour: hour,
      minute: minute,
      targetDate: targetDate,
      repeatType: repeatType,
      daysOfWeek: daysOfWeek,
      title: 'Alarm',
    );
  }
}
