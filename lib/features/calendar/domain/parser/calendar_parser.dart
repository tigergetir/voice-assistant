import '../entities/calendar_query_payload.dart';

abstract final class CalendarParser {
  /// Parses raw command string into CalendarQueryPayload
  static CalendarQueryPayload parse(String rawCommand) {
    if (rawCommand.trim().isEmpty) {
      return const CalendarQueryPayload(actionType: CalendarActionType.unknown);
    }

    final text = rawCommand.replaceAll('’', "'").replaceAll(RegExp(r'[.!?]+$'), '').trim();
    final lower = text.toLowerCase();

    // 1. Action Type Detection
    CalendarActionType actionType = CalendarActionType.create;

    if (lower.contains('bugün') && (lower.contains('göster') || lower.contains('listele') || lower.contains('neler var'))) {
      actionType = CalendarActionType.listToday;
    } else if ((lower.contains('yarın') || lower.contains('yarin')) &&
        (lower.contains('göster') || lower.contains('listele')) &&
        !lower.contains('ekle') &&
        !lower.contains('oluştur')) {
      actionType = CalendarActionType.listTomorrow;
    } else if (lower.contains('hafta') || lower.contains('haftalık')) {
      actionType = CalendarActionType.listWeek;
    } else if (lower.contains('sil') || lower.contains('kaldır') || lower.contains('iptal')) {
      actionType = CalendarActionType.delete;
    } else if (lower.contains('güncelle') || lower.contains('düzenle')) {
      actionType = CalendarActionType.update;
    } else if (lower.contains('listele') || lower.contains('göster') || lower.contains('neler var')) {
      actionType = CalendarActionType.listAll;
    }

    if (actionType != CalendarActionType.create && actionType != CalendarActionType.update) {
      return CalendarQueryPayload(actionType: actionType);
    }

    // 2. Reminder Minutes Detection (0, 5, 10, 15, 30, 60)
    int reminderMinutes = 15;
    if (lower.contains('1 saat önce') || lower.contains('60 dk') || lower.contains('60 dakika')) {
      reminderMinutes = 60;
    } else if (lower.contains('30 dk') || lower.contains('30 dakika')) {
      reminderMinutes = 30;
    } else if (lower.contains('10 dk') || lower.contains('10 dakika')) {
      reminderMinutes = 10;
    } else if (lower.contains('5 dk') || lower.contains('5 dakika')) {
      reminderMinutes = 5;
    } else if (lower.contains('hatırlatma yok') || lower.contains('0 dk')) {
      reminderMinutes = 0;
    }

    // 3. Time Extraction (HH:MM)
    int hour = 14;
    int minute = 0;
    bool hasTimeSpec = false;

    final timeRegex = RegExp(r'(\d{1,2})[:.](\d{2})');
    final timeMatch = timeRegex.firstMatch(text);

    if (timeMatch != null) {
      hour = int.tryParse(timeMatch.group(1)!) ?? 14;
      minute = int.tryParse(timeMatch.group(2)!) ?? 0;
      hasTimeSpec = true;
    } else {
      final singleHourRegex = RegExp(r'(?:saat\s+)?(\d{1,2})(?:\x27?[te|de|ye|ya])?', caseSensitive: false);
      final singleMatch = singleHourRegex.firstMatch(text);
      if (singleMatch != null) {
        final val = int.tryParse(singleMatch.group(1)!);
        if (val != null && val >= 0 && val <= 24) {
          hour = val;
          hasTimeSpec = true;
        }
      }
    }

    if (lower.contains('akşam') && hour < 12) {
      hour += 12;
    }

    // 4. Date Calculation
    final now = DateTime.now();
    DateTime targetDate = DateTime(now.year, now.month, now.day);

    if (lower.contains('yarın') || lower.contains('yarin')) {
      targetDate = targetDate.add(const Duration(days: 1));
    }

    final startTime = DateTime(targetDate.year, targetDate.month, targetDate.day, hour, minute);
    final endTime = startTime.add(const Duration(hours: 1)); // Default 1 hour duration

    // 5. Title Extraction
    String cleanedTitle = text;

    final stripPatterns = [
      RegExp(r'takvime\s+', caseSensitive: false),
      RegExp(r'takvimime\s+', caseSensitive: false),
      RegExp(r'yarın\s+', caseSensitive: false),
      RegExp(r'yarin\s+', caseSensitive: false),
      RegExp(r'bugün\s+', caseSensitive: false),
      RegExp(r'saat\s+\d{1,2}[:.]\d{2}(?:\x27?(?:te|de|ye|ya|t|d))?\s*', caseSensitive: false),
      RegExp(r'\d{1,2}[:.]\d{2}(?:\x27?(?:te|de|ye|ya|t|d))?\s*', caseSensitive: false),
      RegExp(r'saat\s+\d{1,2}(?:\x27?(?:te|de|ye|ya|t|d))?\s*', caseSensitive: false),
      RegExp(r'(?:\s+|^)ekle$', caseSensitive: false),
      RegExp(r'(?:\s+|^)oluştur$', caseSensitive: false),
      RegExp(r'(?:\s+|^)kaydet$', caseSensitive: false),
      RegExp(r'\s+\d+\s+dakika\s+önce$', caseSensitive: false),
    ];

    for (final pattern in stripPatterns) {
      cleanedTitle = cleanedTitle.replaceAll(pattern, '').trim();
    }

    if (cleanedTitle.isEmpty) {
      cleanedTitle = '';
    } else {
      // Capitalize first letter
      cleanedTitle = cleanedTitle[0].toUpperCase() + cleanedTitle.substring(1);
    }

    return CalendarQueryPayload(
      actionType: actionType,
      title: cleanedTitle,
      startTime: startTime,
      endTime: endTime,
      reminderMinutes: reminderMinutes,
    );
  }
}
