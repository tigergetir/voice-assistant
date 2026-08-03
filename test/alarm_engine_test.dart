import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/alarm/data/repository/alarm_repository_impl.dart';
import 'package:jarvis/features/alarm/domain/entities/alarm_query_payload.dart';
import 'package:jarvis/features/alarm/domain/entities/alarm_repeat_type.dart';
import 'package:jarvis/features/alarm/domain/parser/alarm_parser.dart';
import 'package:jarvis/features/alarm/domain/platform/alarm_platform_service.dart';
import 'package:jarvis/features/alarm/domain/services/alarm_engine_service.dart';
import 'package:jarvis/features/permission/handlers/base_permission_handler.dart';
import 'package:jarvis/features/permission/models/jarvis_permission.dart';
import 'package:jarvis/features/permission/models/jarvis_permission_status.dart';
import 'package:jarvis/features/permission/repository/permission_repository.dart';
import 'package:jarvis/features/permission/services/permission_engine.dart';

class TestAlarmPermissionHandler extends BasePermissionHandler {
  JarvisPermissionStatus mockStatus;

  TestAlarmPermissionHandler([this.mockStatus = JarvisPermissionStatus.granted]);

  @override
  JarvisPermission get permission => JarvisPermission.notification;

  @override
  Future<JarvisPermissionStatus> checkStatus() async => mockStatus;

  @override
  Future<JarvisPermissionStatus> requestPermission() async => mockStatus;
}

class TestAlarmPlatformService extends AlarmPlatformServiceImpl {
  final List<String> scheduledAlarmIds = [];
  final List<String> cancelledAlarmIds = [];

  @override
  Future<bool> scheduleAlarm(dynamic alarm) async {
    scheduledAlarmIds.add(alarm.id as String);
    return true;
  }

  @override
  Future<bool> cancelAlarm(String alarmId) async {
    cancelledAlarmIds.add(alarmId);
    return true;
  }
}

void main() {
  late AlarmRepositoryImpl repository;
  late TestAlarmPlatformService platformService;
  late PermissionRepository permissionRepository;
  late PermissionEngine permissionEngine;
  late AlarmEngineService service;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    repository = AlarmRepositoryImpl();
    platformService = TestAlarmPlatformService();

    permissionRepository = PermissionRepository();
    permissionEngine = PermissionEngine(repository: permissionRepository);
    permissionEngine.registerHandler(TestAlarmPermissionHandler(JarvisPermissionStatus.granted));
    permissionRepository.updateStatus(JarvisPermission.notification, JarvisPermissionStatus.granted);
    await permissionEngine.initialize();

    service = AlarmEngineService(
      repository: repository,
      platformService: platformService,
      permissionEngine: permissionEngine,
    );
    await service.init();
  });

  group('Sprint 17 - Alarm & Reminder Engine Unit Tests', () {
    test('1. AlarmParser extracts time, date, repetition, and actions correctly', () {
      final p1 = AlarmParser.parse("Yarın sabah 7'ye alarm kur.");
      expect(p1.actionType, equals(AlarmActionType.create));
      expect(p1.hour, equals(7));

      final p2 = AlarmParser.parse("Saat 18:30'a alarm kur.");
      expect(p2.actionType, equals(AlarmActionType.create));
      expect(p2.hour, equals(18));
      expect(p2.minute, equals(30));

      final p3 = AlarmParser.parse("Hafta içi her gün 08:00 alarmı oluştur.");
      expect(p3.actionType, equals(AlarmActionType.create));
      expect(p3.hour, equals(8));
      expect(p3.repeatType, equals(AlarmRepeatType.weekdays));
      expect(p3.daysOfWeek, equals(const [1, 2, 3, 4, 5]));

      final p4 = AlarmParser.parse("Alarmımı iptal et.");
      expect(p4.actionType, equals(AlarmActionType.delete));

      final p5 = AlarmParser.parse("Alarmları listele.");
      expect(p5.actionType, equals(AlarmActionType.list));
    });

    test('2. Single one-shot alarm creation ("Yarın sabah 7\'ye alarm kur.")', () async {
      final result = await service.processAlarmCommand("Yarın sabah 7'ye alarm kur.");

      expect(result.success, isTrue);
      expect(result.alarm, isNotNull);
      expect(result.alarm!.nextTriggerTime.hour, equals(7));
      expect(result.alarm!.nextTriggerTime.minute, equals(0));
      expect(result.responseMessage, contains('07:00'));
      expect(platformService.scheduledAlarmIds.length, equals(1));
    });

    test('3. Specific time alarm creation ("Saat 18:30\'a alarm kur.")', () async {
      final result = await service.processAlarmCommand("Saat 18:30'a alarm kur.");

      expect(result.success, isTrue);
      expect(result.alarm, isNotNull);
      expect(result.alarm!.nextTriggerTime.hour, equals(18));
      expect(result.alarm!.nextTriggerTime.minute, equals(30));
      expect(result.responseMessage, contains('18:30'));
    });

    test('4. Repeating weekdays alarm creation ("Hafta içi her gün 08:00 alarmı oluştur.")', () async {
      final result = await service.processAlarmCommand("Hafta içi her gün 08:00 alarmı oluştur.");

      expect(result.success, isTrue);
      expect(result.alarm, isNotNull);
      expect(result.alarm!.repeatType, equals(AlarmRepeatType.weekdays));
      expect(result.alarm!.daysOfWeek, equals(const [1, 2, 3, 4, 5]));
    });

    test('5. Past time selection advances to next day', () async {
      // Create alarm for past hour today (e.g. 01:00 AM)
      final result = await service.processAlarmCommand("Saat 01:00'e alarm kur.");

      expect(result.success, isTrue);
      expect(result.alarm, isNotNull);
      expect(result.alarm!.nextTriggerTime.isAfter(DateTime.now()), isTrue);
    });

    test('6. Alarm cancellation and deletion', () async {
      await service.processAlarmCommand("Saat 09:00'a alarm kur.");
      expect((await repository.getAllAlarms()).length, equals(1));

      final result = await service.processAlarmCommand("Alarmımı iptal et.");

      expect(result.success, isTrue);
      expect((await repository.getAllAlarms()).length, equals(0));
      expect(platformService.cancelledAlarmIds.length, equals(1));
    });

    test('7. Alarm listing and toggle active state', () async {
      await service.processAlarmCommand("Saat 07:00'ye alarm kur.");
      await service.processAlarmCommand("Saat 08:00'e alarm kur.");

      final listResult = await service.processAlarmCommand("Alarmları listele.");
      expect(listResult.success, isTrue);
      expect(listResult.responseMessage, contains('2 adet alarmınız bulunmaktadır'));

      // Toggle first alarm off
      final alarms = await repository.getAllAlarms();
      await service.toggleAlarm(alarms.first.id, false);

      final activeCount = await repository.getActiveCount();
      expect(activeCount, equals(1));
    });
  });
}
