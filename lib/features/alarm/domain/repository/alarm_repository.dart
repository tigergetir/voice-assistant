import '../entities/jarvis_alarm.dart';

abstract class AlarmRepository {
  Future<void> saveAlarm(JarvisAlarm alarm);
  Future<void> deleteAlarm(String id);
  Future<JarvisAlarm?> getAlarmById(String id);
  Future<List<JarvisAlarm>> getAllAlarms();
  Future<List<JarvisAlarm>> getUpcomingAlarms();
  Future<int> getActiveCount();
  Future<JarvisAlarm?> getLatestAlarm();
  Future<void> clearAll();
}
