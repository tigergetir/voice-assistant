import 'package:intl/intl.dart';
import '../../../../core/utils/logger/app_logger.dart';
import '../../../../features/permission/models/jarvis_permission.dart';
import '../../../../features/permission/models/jarvis_permission_status.dart';
import '../../../../features/permission/services/permission_engine.dart';
import '../entities/alarm_query_payload.dart';
import '../entities/alarm_repeat_type.dart';
import '../entities/alarm_result.dart';
import '../entities/jarvis_alarm.dart';
import '../parser/alarm_parser.dart';
import '../platform/alarm_platform_service.dart';
import '../repository/alarm_repository.dart';

class AlarmEngineService {
  final AlarmRepository repository;
  final AlarmPlatformService platformService;
  final PermissionEngine permissionEngine;

  AlarmEngineService({
    required this.repository,
    required this.platformService,
    required this.permissionEngine,
  });

  Future<void> init() async {
    AppLogger.info('AlarmEngineService initialized.');
  }

  /// Processes alarm commands (create, list, cancel/delete, toggle)
  Future<AlarmResult> processAlarmCommand(String commandText) async {
    final payload = AlarmParser.parse(commandText);

    switch (payload.actionType) {
      case AlarmActionType.list:
        return await listAlarmsResponse();
      case AlarmActionType.delete:
        return await deleteUpcomingAlarmResponse();
      case AlarmActionType.create:
      default:
        return await _createAlarmFromPayload(payload);
    }
  }

  Future<AlarmResult> _createAlarmFromPayload(AlarmQueryPayload payload) async {
    // 1. Check Notification / Alarm Permission
    final permissionStatus = await permissionEngine.checkPermission(JarvisPermission.notification);
    if (permissionStatus != JarvisPermissionStatus.granted) {
      return AlarmResult.failure(
        errorMessage: 'Bildirim/Alarm izni eksik.',
        responseMessage: 'Alarm oluşturabilmek için bildirim izni gereklidir.',
      );
    }

    if (payload.hour == null) {
      return AlarmResult.failure(
        errorMessage: 'Alarm saati anlaşılamadı.',
        responseMessage: 'Alarm kurulacak saati anlayamadım. Lütfen "Saat 07:00\'e alarm kur" şeklinde belirtin.',
      );
    }

    final now = DateTime.now();
    final hour = payload.hour!;
    final minute = payload.minute ?? 0;

    DateTime baseDate = payload.targetDate ?? DateTime(now.year, now.month, now.day);
    DateTime triggerTime = DateTime(
      baseDate.year,
      baseDate.month,
      baseDate.day,
      hour,
      minute,
    );

    // If target time is in the past for today, advance to tomorrow
    if (triggerTime.isBefore(now)) {
      triggerTime = triggerTime.add(const Duration(days: 1));
    }

    final timeString = '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    final title = payload.repeatType == AlarmRepeatType.none
        ? 'Alarm ($timeString)'
        : 'Alarm (${payload.repeatType.label} $timeString)';

    final alarm = JarvisAlarm(
      id: 'alarm_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      time: triggerTime,
      repeatType: payload.repeatType,
      daysOfWeek: payload.daysOfWeek,
      enabled: true,
      createdAt: now,
      updatedAt: now,
      nextTriggerTime: triggerTime,
    );

    await repository.saveAlarm(alarm);
    await platformService.scheduleAlarm(alarm);

    final timeFormat = DateFormat('HH:mm');
    final formattedTime = timeFormat.format(triggerTime);
    String responseMsg;

    if (payload.repeatType != AlarmRepeatType.none) {
      responseMsg = '$title başarıyla oluşturuldu.';
    } else {
      final isTomorrow = triggerTime.day != now.day;
      final dayPrefix = isTomorrow ? 'Yarın ' : '';
      responseMsg = '$dayPrefix saat $formattedTime için alarmınız kuruldu.';
    }

    return AlarmResult.successful(
      alarm: alarm,
      responseMessage: responseMsg,
    );
  }

  Future<AlarmResult> listAlarmsResponse() async {
    final alarms = await repository.getAllAlarms();
    if (alarms.isEmpty) {
      return AlarmResult(
        success: true,
        responseMessage: 'Kurulu herhangi bir alarmınız bulunmamaktadır.',
        timestamp: DateTime.now(),
      );
    }

    final timeFormat = DateFormat('HH:mm');
    final buffer = StringBuffer('${alarms.length} adet alarmınız bulunmaktadır:\n');
    for (var i = 0; i < alarms.length; i++) {
      final a = alarms[i];
      final statusStr = a.enabled ? 'Aktif' : 'Pasif';
      buffer.write('${i + 1}) [${a.repeatType.label}] ${timeFormat.format(a.nextTriggerTime)} ($statusStr)\n');
    }

    return AlarmResult(
      success: true,
      alarm: alarms.first,
      responseMessage: buffer.toString().trim(),
      timestamp: DateTime.now(),
    );
  }

  Future<AlarmResult> deleteUpcomingAlarmResponse() async {
    final upcoming = await repository.getUpcomingAlarms();
    if (upcoming.isEmpty) {
      final all = await repository.getAllAlarms();
      if (all.isEmpty) {
        return AlarmResult.failure(
          errorMessage: 'Silinecek alarm yok.',
          responseMessage: 'İptal edilecek kurulu alarm bulunamadı.',
        );
      }
      final toDelete = all.first;
      await repository.deleteAlarm(toDelete.id);
      await platformService.cancelAlarm(toDelete.id);
      return AlarmResult(
        success: true,
        responseMessage: '${toDelete.title} iptal edildi.',
        timestamp: DateTime.now(),
      );
    }

    final toDelete = upcoming.first;
    await repository.deleteAlarm(toDelete.id);
    await platformService.cancelAlarm(toDelete.id);

    return AlarmResult(
      success: true,
      responseMessage: '${toDelete.title} başarıyla iptal edildi.',
      timestamp: DateTime.now(),
    );
  }

  Future<bool> toggleAlarm(String id, bool enabled) async {
    final alarm = await repository.getAlarmById(id);
    if (alarm == null) return false;

    final updated = alarm.copyWith(enabled: enabled, updatedAt: DateTime.now());
    await repository.saveAlarm(updated);

    if (enabled) {
      await platformService.scheduleAlarm(updated);
    } else {
      await platformService.cancelAlarm(id);
    }

    return true;
  }

  Future<List<JarvisAlarm>> getUpcomingAlarms() async {
    return await repository.getUpcomingAlarms();
  }

  Future<List<JarvisAlarm>> getAllAlarms() async {
    return await repository.getAllAlarms();
  }

  Future<int> getActiveCount() async {
    return await repository.getActiveCount();
  }

  Future<JarvisAlarm?> getLatestAlarm() async {
    return await repository.getLatestAlarm();
  }

  Future<void> dispose() async {}
}
