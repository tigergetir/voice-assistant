import '../../domain/entities/jarvis_alarm.dart';
import '../../domain/repository/alarm_repository.dart';
import '../../../../core/utils/logger/app_logger.dart';

class AlarmRepositoryImpl implements AlarmRepository {
  final Map<String, JarvisAlarm> _storage = {};

  @override
  Future<void> saveAlarm(JarvisAlarm alarm) async {
    _storage[alarm.id] = alarm;
    AppLogger.info(
      'Alarm Saved: ID=${alarm.id}, Title="${alarm.title}", NextTrigger=${alarm.nextTriggerTime.toIso8601String()}',
    );
  }

  @override
  Future<void> deleteAlarm(String id) async {
    _storage.remove(id);
    AppLogger.info('Alarm Deleted: ID=$id');
  }

  @override
  Future<JarvisAlarm?> getAlarmById(String id) async {
    return _storage[id];
  }

  @override
  Future<List<JarvisAlarm>> getAllAlarms() async {
    final list = _storage.values.toList();
    list.sort((a, b) => a.nextTriggerTime.compareTo(b.nextTriggerTime));
    return List.unmodifiable(list);
  }

  @override
  Future<List<JarvisAlarm>> getUpcomingAlarms() async {
    final now = DateTime.now();
    final list = _storage.values.where((a) => a.enabled && a.nextTriggerTime.isAfter(now)).toList();
    list.sort((a, b) => a.nextTriggerTime.compareTo(b.nextTriggerTime));
    return List.unmodifiable(list);
  }

  @override
  Future<int> getActiveCount() async {
    return _storage.values.where((a) => a.enabled).length;
  }

  @override
  Future<JarvisAlarm?> getLatestAlarm() async {
    final list = _storage.values.toList();
    if (list.isEmpty) return null;
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list.first;
  }

  @override
  Future<void> clearAll() async {
    _storage.clear();
  }
}
