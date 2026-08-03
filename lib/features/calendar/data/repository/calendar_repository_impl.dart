import '../../domain/entities/calendar_event.dart';
import '../../domain/repository/calendar_repository.dart';
import '../../../../core/utils/logger/app_logger.dart';

class CalendarRepositoryImpl implements CalendarRepository {
  final Map<String, CalendarEvent> _storage = {};

  @override
  Future<void> saveEvent(CalendarEvent event) async {
    _storage[event.id] = event;
    AppLogger.info('Calendar Event Saved: ID=${event.id}, Title="${event.title}", Start=${event.startTime.toIso8601String()}');
  }

  @override
  Future<void> deleteEvent(String id) async {
    _storage.remove(id);
    AppLogger.info('Calendar Event Deleted: ID=$id');
  }

  @override
  Future<CalendarEvent?> getEventById(String id) async {
    return _storage[id];
  }

  @override
  Future<List<CalendarEvent>> getEventsForDateRange(DateTime start, DateTime end) async {
    final list = _storage.values.where((e) {
      return (e.startTime.isAfter(start) || e.startTime.isAtSameMomentAs(start)) &&
             (e.startTime.isBefore(end) || e.startTime.isAtSameMomentAs(end));
    }).toList();

    list.sort((a, b) => a.startTime.compareTo(b.startTime));
    return List.unmodifiable(list);
  }

  @override
  Future<List<CalendarEvent>> getTodayEvents() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day, 0, 0, 0);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    return getEventsForDateRange(startOfDay, endOfDay);
  }

  @override
  Future<List<CalendarEvent>> getUpcomingEvents() async {
    final now = DateTime.now();
    final list = _storage.values.where((e) => e.startTime.isAfter(now)).toList();
    list.sort((a, b) => a.startTime.compareTo(b.startTime));
    return List.unmodifiable(list);
  }

  @override
  Future<List<CalendarEvent>> getAllEvents() async {
    final list = _storage.values.toList();
    list.sort((a, b) => a.startTime.compareTo(b.startTime));
    return List.unmodifiable(list);
  }

  @override
  Future<CalendarEvent?> getLatestEvent() async {
    final list = _storage.values.toList();
    if (list.isEmpty) return null;
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list.first;
  }

  @override
  Future<int> getTotalEventsCount() async {
    return _storage.length;
  }

  @override
  Future<int> getTodayEventsCount() async {
    final today = await getTodayEvents();
    return today.length;
  }

  @override
  Future<void> clearAll() async {
    _storage.clear();
  }
}
