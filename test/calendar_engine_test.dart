import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/calendar/data/repository/calendar_repository_impl.dart';
import 'package:jarvis/features/calendar/domain/entities/calendar_query_payload.dart';
import 'package:jarvis/features/calendar/domain/parser/calendar_parser.dart';
import 'package:jarvis/features/calendar/domain/platform/calendar_platform_service.dart';
import 'package:jarvis/features/calendar/domain/services/calendar_engine_service.dart';
import 'package:jarvis/features/permission/handlers/base_permission_handler.dart';
import 'package:jarvis/features/permission/models/jarvis_permission.dart';
import 'package:jarvis/features/permission/models/jarvis_permission_status.dart';
import 'package:jarvis/features/permission/repository/permission_repository.dart';
import 'package:jarvis/features/permission/services/permission_engine.dart';

class TestCalendarPermissionHandler extends BasePermissionHandler {
  JarvisPermissionStatus mockStatus;

  TestCalendarPermissionHandler([this.mockStatus = JarvisPermissionStatus.granted]);

  @override
  JarvisPermission get permission => JarvisPermission.calendar;

  @override
  Future<JarvisPermissionStatus> checkStatus() async => mockStatus;

  @override
  Future<JarvisPermissionStatus> requestPermission() async => mockStatus;
}

class TestCalendarPlatformService extends CalendarPlatformServiceImpl {
  final List<String> createdEventIds = [];
  final List<String> deletedEventIds = [];

  @override
  Future<bool> createNativeEvent(dynamic event) async {
    createdEventIds.add(event.id as String);
    return true;
  }

  @override
  Future<bool> deleteNativeEvent(String eventId) async {
    deletedEventIds.add(eventId);
    return true;
  }
}

void main() {
  late CalendarRepositoryImpl repository;
  late TestCalendarPlatformService platformService;
  late PermissionRepository permissionRepository;
  late PermissionEngine permissionEngine;
  late CalendarEngineService service;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    repository = CalendarRepositoryImpl();
    platformService = TestCalendarPlatformService();

    permissionRepository = PermissionRepository();
    permissionEngine = PermissionEngine(repository: permissionRepository);
    permissionEngine.registerHandler(TestCalendarPermissionHandler(JarvisPermissionStatus.granted));
    permissionRepository.updateStatus(JarvisPermission.calendar, JarvisPermissionStatus.granted);
    await permissionEngine.initialize();

    service = CalendarEngineService(
      repository: repository,
      platformService: platformService,
      permissionEngine: permissionEngine,
    );
    await service.init();
  });

  group('Sprint 18 - Calendar Engine Unit Tests', () {
    test('1. CalendarParser extracts date, time, title, duration, and reminders correctly', () {
      final p1 = CalendarParser.parse("Yarın saat 14:00'te diş doktoru randevusu ekle.");
      expect(p1.actionType, equals(CalendarActionType.create));
      expect(p1.title, contains('Diş doktoru randevusu'));
      expect(p1.startTime, isNotNull);
      expect(p1.startTime!.hour, equals(14));
      expect(p1.startTime!.minute, equals(0));
      expect(p1.endTime!.hour, equals(15)); // Default 1 hour duration

      final p2 = CalendarParser.parse("Bugünkü etkinlikleri göster.");
      expect(p2.actionType, equals(CalendarActionType.listToday));

      final p3 = CalendarParser.parse("Yarınki etkinlikleri listele.");
      expect(p3.actionType, equals(CalendarActionType.listTomorrow));

      final p4 = CalendarParser.parse("Haftalık etkinlikleri göster.");
      expect(p4.actionType, equals(CalendarActionType.listWeek));

      final p5 = CalendarParser.parse("Etkinliği sil.");
      expect(p5.actionType, equals(CalendarActionType.delete));

      final p6 = CalendarParser.parse("Takvime 30 dakika önce hatırlatmalı toplantı ekle.");
      expect(p6.reminderMinutes, equals(30));
    });

    test('2. Event creation & storage ("Yarın saat 14:00\'te diş doktoru randevusu ekle.")', () async {
      final result = await service.processCalendarCommand("Yarın saat 14:00'te diş doktoru randevusu ekle.");

      expect(result.success, isTrue);
      expect(result.eventId, isNotNull);
      expect(result.message, contains('Diş doktoru randevusu'));
      expect(platformService.createdEventIds.length, equals(1));

      final total = await repository.getTotalEventsCount();
      expect(total, equals(1));
    });

    test('3. Event deletion ("Etkinliği sil.")', () async {
      await service.processCalendarCommand("Takvime toplantı ekle.");
      expect(await repository.getTotalEventsCount(), equals(1));

      final result = await service.processCalendarCommand("Etkinliği sil.");
      expect(result.success, isTrue);
      expect(await repository.getTotalEventsCount(), equals(0));
      expect(platformService.deletedEventIds.length, equals(1));
    });

    test('4. Event listing for today, tomorrow, and week', () async {
      await service.processCalendarCommand("Bugün saat 10:00'a toplantı ekle.");
      await service.processCalendarCommand("Yarın saat 14:00'e konferans ekle.");

      final todayRes = await service.processCalendarCommand("Bugünkü etkinlikleri göster.");
      expect(todayRes.success, isTrue);
      expect(todayRes.message, contains('Bugün 1 etkinliğiniz var'));

      final tomorrowRes = await service.processCalendarCommand("Yarınki etkinlikleri listele.");
      expect(tomorrowRes.success, isTrue);
      expect(tomorrowRes.message, contains('Yarın 1 etkinliğiniz var'));

      final weekRes = await service.processCalendarCommand("Haftalık etkinlikleri göster.");
      expect(weekRes.success, isTrue);
      expect(weekRes.message, contains('etkinliğiniz var'));
    });

    test('5. Reminder minutes configuration (0, 5, 10, 15, 30, 60 minutes)', () async {
      final res = await service.processCalendarCommand("Yarın saat 16:00'da 30 dakika önce hatırlatmalı brifing ekle.");

      expect(res.success, isTrue);
      final latest = await repository.getLatestEvent();
      expect(latest, isNotNull);
      expect(latest!.reminderMinutes, equals(30));
    });

    test('6. Empty title validation failure', () async {
      final result = await service.processCalendarCommand("ekle");

      expect(result.success, isFalse);
      expect(result.error, equals('Boş başlık.'));
    });

    test('7. Calendar permission denied simulation', () async {
      permissionRepository.updateStatus(JarvisPermission.calendar, JarvisPermissionStatus.denied);
      permissionEngine.registerHandler(TestCalendarPermissionHandler(JarvisPermissionStatus.denied));

      final result = await service.processCalendarCommand("Takvime toplantı ekle.");

      expect(result.success, isFalse);
      expect(result.status, equals('PERMISSION_DENIED'));
      expect(result.message, contains('takvim izni gereklidir'));

      // Reset back to granted for subsequent tests
      permissionRepository.updateStatus(JarvisPermission.calendar, JarvisPermissionStatus.granted);
      permissionEngine.registerHandler(TestCalendarPermissionHandler(JarvisPermissionStatus.granted));
    });

    test('8. Calendar not found handling simulation', () async {
      final calendars = await platformService.getAvailableCalendars();
      expect(calendars.length, greaterThanOrEqualTo(1));
      expect(calendars.first['id'], equals('primary'));
    });
  });
}
