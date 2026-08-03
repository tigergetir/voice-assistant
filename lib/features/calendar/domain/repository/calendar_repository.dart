import '../entities/calendar_event.dart';

abstract class CalendarRepository {
  Future<void> saveEvent(CalendarEvent event);
  Future<void> deleteEvent(String id);
  Future<CalendarEvent?> getEventById(String id);
  Future<List<CalendarEvent>> getEventsForDateRange(DateTime start, DateTime end);
  Future<List<CalendarEvent>> getTodayEvents();
  Future<List<CalendarEvent>> getUpcomingEvents();
  Future<List<CalendarEvent>> getAllEvents();
  Future<CalendarEvent?> getLatestEvent();
  Future<int> getTotalEventsCount();
  Future<int> getTodayEventsCount();
  Future<void> clearAll();
}
