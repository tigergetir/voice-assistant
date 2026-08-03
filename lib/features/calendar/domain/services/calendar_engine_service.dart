import 'package:intl/intl.dart';
import '../../../../core/utils/logger/app_logger.dart';
import '../../../../features/permission/models/jarvis_permission.dart';
import '../../../../features/permission/models/jarvis_permission_status.dart';
import '../../../../features/permission/services/permission_engine.dart';
import '../entities/calendar_event.dart';
import '../entities/calendar_query_payload.dart';
import '../entities/calendar_result.dart';
import '../parser/calendar_parser.dart';
import '../platform/calendar_platform_service.dart';
import '../repository/calendar_repository.dart';

class CalendarEngineService {
  final CalendarRepository repository;
  final CalendarPlatformService platformService;
  final PermissionEngine permissionEngine;

  CalendarEngineService({
    required this.repository,
    required this.platformService,
    required this.permissionEngine,
  });

  Future<void> init() async {
    AppLogger.info('CalendarEngineService initialized.');
  }

  /// Processes calendar commands (create, list today/tomorrow/week, delete, update)
  Future<CalendarResult> processCalendarCommand(String commandText) async {
    final stopwatch = Stopwatch()..start();

    // 1. Check Calendar Permission via PermissionEngine
    final permissionStatus = await permissionEngine.checkPermission(JarvisPermission.calendar);
    if (permissionStatus != JarvisPermissionStatus.granted) {
      stopwatch.stop();
      return CalendarResult.failure(
        message: 'Takvime erişebilmek için takvim izni gereklidir.',
        error: 'Takvim izni reddedildi.',
        executionTime: stopwatch.elapsed,
        status: 'PERMISSION_DENIED',
      );
    }

    final payload = CalendarParser.parse(commandText);

    switch (payload.actionType) {
      case CalendarActionType.listToday:
        return await _listTodayEventsResponse(stopwatch);
      case CalendarActionType.listTomorrow:
        return await _listTomorrowEventsResponse(stopwatch);
      case CalendarActionType.listWeek:
        return await _listWeekEventsResponse(stopwatch);
      case CalendarActionType.listAll:
        return await _listAllEventsResponse(stopwatch);
      case CalendarActionType.delete:
        return await _deleteEventResponse(payload, stopwatch);
      case CalendarActionType.update:
      case CalendarActionType.create:
      default:
        return await _createEventFromPayload(payload, stopwatch);
    }
  }

  Future<CalendarResult> _createEventFromPayload(
    CalendarQueryPayload payload,
    Stopwatch stopwatch,
  ) async {
    final title = payload.title?.trim() ?? '';
    if (title.isEmpty) {
      stopwatch.stop();
      return CalendarResult.failure(
        message: 'Etkinlik başlığı boş olamaz.',
        error: 'Boş başlık.',
        executionTime: stopwatch.elapsed,
      );
    }

    final now = DateTime.now();
    final startTime = payload.startTime ?? now.add(const Duration(hours: 1));
    final endTime = payload.endTime ?? startTime.add(const Duration(hours: 1));

    if (endTime.isBefore(startTime)) {
      stopwatch.stop();
      return CalendarResult.failure(
        message: 'Etkinlik bitiş zamanı başlangıç zamanından önce olamaz.',
        error: 'Geçersiz zaman aralığı.',
        executionTime: stopwatch.elapsed,
      );
    }

    final event = CalendarEvent(
      id: 'event_${DateTime.now().millisecondsSinceEpoch}',
      calendarId: 'primary',
      title: title,
      description: payload.description,
      location: payload.location,
      startTime: startTime,
      endTime: endTime,
      allDay: payload.allDay,
      reminderMinutes: payload.reminderMinutes,
      createdAt: now,
      updatedAt: now,
    );

    await repository.saveEvent(event);
    await platformService.createNativeEvent(event);
    stopwatch.stop();

    final timeFormat = DateFormat('HH:mm');
    final isTomorrow = startTime.day != now.day;
    final dayPrefix = isTomorrow ? 'Yarın ' : '';
    final formattedTime = timeFormat.format(startTime);

    final responseMsg = '$dayPrefix saat $formattedTime için "$title" etkinliği takviminize eklendi (${event.reminderMinutes} dk önce hatırlatma).';

    return CalendarResult.successful(
      eventId: event.id,
      message: responseMsg,
      executionTime: stopwatch.elapsed,
    );
  }

  Future<CalendarResult> _listTodayEventsResponse(Stopwatch stopwatch) async {
    final events = await repository.getTodayEvents();
    stopwatch.stop();

    if (events.isEmpty) {
      return CalendarResult.successful(
        message: 'Bugün için planlanmış herhangi bir etkinliğiniz bulunmuyor.',
        executionTime: stopwatch.elapsed,
      );
    }

    final timeFormat = DateFormat('HH:mm');
    final buffer = StringBuffer('Bugün ${events.length} etkinliğiniz var:\n');
    for (var i = 0; i < events.length; i++) {
      final e = events[i];
      buffer.write('${i + 1}) ${timeFormat.format(e.startTime)} - ${e.title}\n');
    }

    return CalendarResult.successful(
      message: buffer.toString().trim(),
      executionTime: stopwatch.elapsed,
    );
  }

  Future<CalendarResult> _listTomorrowEventsResponse(Stopwatch stopwatch) async {
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));
    final startOfDay = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 0, 0);
    final endOfDay = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 23, 59);

    final events = await repository.getEventsForDateRange(startOfDay, endOfDay);
    stopwatch.stop();

    if (events.isEmpty) {
      return CalendarResult.successful(
        message: 'Yarın için planlanmış herhangi bir etkinliğiniz bulunmuyor.',
        executionTime: stopwatch.elapsed,
      );
    }

    final timeFormat = DateFormat('HH:mm');
    final buffer = StringBuffer('Yarın ${events.length} etkinliğiniz var:\n');
    for (var i = 0; i < events.length; i++) {
      final e = events[i];
      buffer.write('${i + 1}) ${timeFormat.format(e.startTime)} - ${e.title}\n');
    }

    return CalendarResult.successful(
      message: buffer.toString().trim(),
      executionTime: stopwatch.elapsed,
    );
  }

  Future<CalendarResult> _listWeekEventsResponse(Stopwatch stopwatch) async {
    final now = DateTime.now();
    final endOfWeek = now.add(const Duration(days: 7));
    final events = await repository.getEventsForDateRange(now, endOfWeek);
    stopwatch.stop();

    if (events.isEmpty) {
      return CalendarResult.successful(
        message: 'Bu hafta için planlanmış etkinliğiniz bulunmuyor.',
        executionTime: stopwatch.elapsed,
      );
    }

    final dateFormat = DateFormat('dd.MM HH:mm');
    final buffer = StringBuffer('Bu hafta ${events.length} etkinliğiniz var:\n');
    for (var i = 0; i < events.length; i++) {
      final e = events[i];
      buffer.write('${i + 1}) ${dateFormat.format(e.startTime)} - ${e.title}\n');
    }

    return CalendarResult.successful(
      message: buffer.toString().trim(),
      executionTime: stopwatch.elapsed,
    );
  }

  Future<CalendarResult> _listAllEventsResponse(Stopwatch stopwatch) async {
    final events = await repository.getAllEvents();
    stopwatch.stop();

    if (events.isEmpty) {
      return CalendarResult.successful(
        message: 'Takviminizde kayıtlı herhangi bir etkinlik bulunmamaktadır.',
        executionTime: stopwatch.elapsed,
      );
    }

    final dateFormat = DateFormat('dd.MM HH:mm');
    final buffer = StringBuffer('Takviminizde toplam ${events.length} etkinlik kayıtlı:\n');
    for (var i = 0; i < events.length; i++) {
      final e = events[i];
      buffer.write('${i + 1}) ${dateFormat.format(e.startTime)} - ${e.title}\n');
    }

    return CalendarResult.successful(
      message: buffer.toString().trim(),
      executionTime: stopwatch.elapsed,
    );
  }

  Future<CalendarResult> _deleteEventResponse(
    CalendarQueryPayload payload,
    Stopwatch stopwatch,
  ) async {
    final upcoming = await repository.getUpcomingEvents();
    if (upcoming.isEmpty) {
      final all = await repository.getAllEvents();
      if (all.isEmpty) {
        stopwatch.stop();
        return CalendarResult.failure(
          message: 'Silinecek herhangi bir etkinlik bulunamadı.',
          error: 'Etkinlik yok.',
          executionTime: stopwatch.elapsed,
        );
      }
      final toDelete = all.first;
      await repository.deleteEvent(toDelete.id);
      await platformService.deleteNativeEvent(toDelete.id);
      stopwatch.stop();

      return CalendarResult.successful(
        eventId: toDelete.id,
        message: '"${toDelete.title}" etkinliği takviminizden silindi.',
        executionTime: stopwatch.elapsed,
      );
    }

    final toDelete = upcoming.first;
    await repository.deleteEvent(toDelete.id);
    await platformService.deleteNativeEvent(toDelete.id);
    stopwatch.stop();

    return CalendarResult.successful(
      eventId: toDelete.id,
      message: '"${toDelete.title}" etkinliği takviminizden silindi.',
      executionTime: stopwatch.elapsed,
    );
  }

  Future<List<CalendarEvent>> getTodayEvents() async {
    return await repository.getTodayEvents();
  }

  Future<List<CalendarEvent>> getUpcomingEvents() async {
    return await repository.getUpcomingEvents();
  }

  Future<List<CalendarEvent>> getAllEvents() async {
    return await repository.getAllEvents();
  }

  Future<CalendarEvent?> getLatestEvent() async {
    return await repository.getLatestEvent();
  }

  Future<int> getTotalEventsCount() async {
    return await repository.getTotalEventsCount();
  }

  Future<int> getTodayEventsCount() async {
    return await repository.getTodayEventsCount();
  }

  Future<void> dispose() async {}
}
