import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/notification/data/repository/notification_repository_impl.dart';
import 'package:jarvis/features/notification/domain/entities/jarvis_notification.dart';
import 'package:jarvis/features/notification/domain/entities/notification_event.dart';
import 'package:jarvis/features/notification/domain/entities/notification_event_type.dart';
import 'package:jarvis/features/notification/domain/parser/notification_parser.dart';
import 'package:jarvis/features/notification/domain/platform/notification_platform_service.dart';
import 'package:jarvis/features/notification/domain/services/notification_engine_service.dart';

class TestNotificationPlatformService implements NotificationPlatformService {
  final StreamController<NotificationEvent> _controller =
      StreamController<NotificationEvent>.broadcast();
  bool mockEnabled;

  TestNotificationPlatformService({this.mockEnabled = true});

  void emit(NotificationEvent event) {
    _controller.add(event);
  }

  @override
  Stream<NotificationEvent> get eventStream => _controller.stream;

  @override
  Future<bool> isListenerEnabled() async => mockEnabled;

  @override
  Future<bool> openListenerSettings() async => true;

  @override
  void dispose() {
    _controller.close();
  }
}

void main() {
  late NotificationRepositoryImpl repository;
  late TestNotificationPlatformService platformService;
  late NotificationEngineService service;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    repository = NotificationRepositoryImpl();
    platformService = TestNotificationPlatformService();

    service = NotificationEngineService(
      repository: repository,
      platformService: platformService,
    );
    await service.init();
  });

  tearDown(() async {
    await service.dispose();
  });

  group('Sprint 16 - Notification Engine Unit Tests', () {
    test('1. New notification received and cached via eventStream', () async {
      final now = DateTime.now();
      final notification = JarvisNotification(
        id: 'n_101',
        packageName: 'com.whatsapp',
        applicationName: 'WhatsApp',
        title: 'Ali Yılmaz',
        text: 'Toplantı saat 15:00\'te başlayacak.',
        timestamp: DateTime(2026, 7, 22, 14, 30),
      );

      platformService.emit(NotificationEvent(
        type: NotificationEventType.received,
        notification: notification,
        timestamp: now,
      ));

      // Pump event stream microtasks
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final cached = await repository.getNotifications();
      expect(cached.length, equals(1));
      expect(cached.first.applicationName, equals('WhatsApp'));
      expect(cached.first.title, equals('Ali Yılmaz'));
    });

    test('2. Removed notification tracking deletes entry from cache', () async {
      final n1 = JarvisNotification(
        id: 'n_102',
        packageName: 'org.telegram.messenger',
        applicationName: 'Telegram',
        title: 'Kanal Duyurusu',
        text: 'Yeni versiyon yayınlandı.',
        timestamp: DateTime(2026, 7, 22, 10, 0),
      );

      await repository.addNotification(n1);
      expect((await repository.getNotifications()).length, equals(1));

      platformService.emit(NotificationEvent(
        type: NotificationEventType.removed,
        notification: n1,
        timestamp: DateTime.now(),
      ));

      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect((await repository.getNotifications()).length, equals(0));
    });

    test('3. Background & Silent notification filtering', () async {
      final silentNotification = JarvisNotification(
        id: 'n_103',
        packageName: 'com.android.vending',
        applicationName: 'Google Play Store',
        title: 'Uygulamalar güncellendi',
        text: '5 uygulama başarıyla güncellendi.',
        isSilent: true,
        timestamp: DateTime(2026, 7, 22, 12, 0),
      );

      await repository.addNotification(silentNotification);
      final stats = await repository.getStats();

      expect(stats.totalCached, equals(1));
      expect(stats.appBreakdown['Google Play Store'], equals(1));
    });

    test('4. BigText & Long content processing', () async {
      final bigTextNotification = JarvisNotification(
        id: 'n_104',
        packageName: 'com.google.android.gm',
        applicationName: 'Gmail',
        title: 'Proje Raporu',
        text: 'Rapor ektedir.',
        bigText: 'Sayın Yetkili, Sprint 16 Notification Engine modülü tamamlanmıştır. Detaylar dokümandadır.',
        timestamp: DateTime(2026, 7, 22, 11, 0),
      );

      await repository.addNotification(bigTextNotification);
      final response = await service.processNotificationCommand('Son bildirimi oku');

      expect(response, contains('Gmail'));
      expect(response, contains('Sprint 16 Notification Engine modülü tamamlanmıştır'));
    });

    test('5. Group notification handling', () async {
      final groupNotification = JarvisNotification(
        id: 'n_105',
        packageName: 'com.whatsapp',
        applicationName: 'WhatsApp',
        title: 'Yazılım Grubu (3 yeni mesaj)',
        text: 'Mehmet: Kod incelemesi hazır.',
        groupKey: 'group_whatsapp_dev',
        conversationId: 'conv_dev_101',
        timestamp: DateTime(2026, 7, 22, 13, 0),
      );

      await repository.addNotification(groupNotification);
      final latest = await repository.getLatestNotification(appName: 'WhatsApp');

      expect(latest, isNotNull);
      expect(latest!.groupKey, equals('group_whatsapp_dev'));
    });

    test('6. 500 Item cache limit auto-pruning test', () async {
      for (var i = 0; i < 550; i++) {
        await repository.addNotification(JarvisNotification(
          id: 'item_$i',
          packageName: 'com.test.app',
          applicationName: 'Test App',
          title: 'Title $i',
          text: 'Text $i',
          timestamp: DateTime.now().add(Duration(seconds: i)),
        ));
      }

      final stats = await repository.getStats();
      expect(stats.totalCached, equals(500));
    });

    test('7. Command: "Son bildirimi oku"', () async {
      await repository.addNotification(JarvisNotification(
        id: 'n_701',
        packageName: 'com.instagram.android',
        applicationName: 'Instagram',
        title: 'Ayşe Kaya',
        text: 'Fotoğrafınızı beğendi.',
        timestamp: DateTime(2026, 7, 22, 14, 0),
      ));

      final response = await service.processNotificationCommand('Son bildirimi oku');
      expect(response, contains('Instagram'));
      expect(response, contains('Ayşe Kaya'));
    });

    test('8. Command: "WhatsApp bildirimlerini göster"', () async {
      await repository.addNotification(JarvisNotification(
        id: 'n_801',
        packageName: 'com.whatsapp',
        applicationName: 'WhatsApp',
        title: 'Ahmet',
        text: 'Neredesin?',
        timestamp: DateTime(2026, 7, 22, 14, 10),
      ));
      await repository.addNotification(JarvisNotification(
        id: 'n_802',
        packageName: 'com.instagram.android',
        applicationName: 'Instagram',
        title: 'Can',
        text: 'Hikaye paylaştı.',
        timestamp: DateTime(2026, 7, 22, 14, 12),
      ));

      final response = await service.processNotificationCommand('WhatsApp bildirimlerini göster');
      expect(response, contains('WhatsApp'));
      expect(response, contains('Ahmet'));
      expect(response, isNot(contains('Instagram')));
    });

    test('9. Command: "Telegram bildirimlerini oku"', () async {
      await repository.addNotification(JarvisNotification(
        id: 'n_901',
        packageName: 'org.telegram.messenger',
        applicationName: 'Telegram',
        title: 'Grup Mesajı',
        text: 'Toplantı başladı.',
        timestamp: DateTime(2026, 7, 22, 14, 20),
      ));

      final response = await service.processNotificationCommand('Telegram bildirimlerini oku');
      expect(response, contains('Telegram'));
      expect(response, contains('Toplantı başladı'));
    });

    test('10. Command: "Instagram bildirimlerini göster"', () async {
      await repository.addNotification(JarvisNotification(
        id: 'n_1001',
        packageName: 'com.instagram.android',
        applicationName: 'Instagram',
        title: 'Zeynep',
        text: 'Sizi takip etmeye başladı.',
        timestamp: DateTime(2026, 7, 22, 14, 25),
      ));

      final response = await service.processNotificationCommand('Instagram bildirimlerini göster');
      expect(response, contains('Instagram'));
      expect(response, contains('Zeynep'));
    });

    test('11. Command: "Bugünkü bildirimleri listele"', () async {
      final now = DateTime.now();
      await repository.addNotification(JarvisNotification(
        id: 'n_1101',
        packageName: 'com.test.today',
        applicationName: 'Test App Today',
        title: 'Bugünün Mesajı',
        text: 'İçerik',
        timestamp: DateTime(now.year, now.month, now.day, 10, 0),
      ));

      final response = await service.processNotificationCommand('Bugünkü bildirimleri listele');
      expect(response, contains('Bugünün Mesajı'));
    });

    test('12. Command: "Son 10 bildirimi göster"', () async {
      for (var i = 0; i < 15; i++) {
        await repository.addNotification(JarvisNotification(
          id: 'n_limit_$i',
          packageName: 'com.test.limit',
          applicationName: 'App $i',
          title: 'Title $i',
          text: 'Text $i',
          timestamp: DateTime.now().add(Duration(minutes: i)),
        ));
      }

      final payload = NotificationParser.parseCommand('Son 10 bildirimi göster');
      expect(payload.limit, equals(10));

      final list = await repository.getNotifications(limit: payload.limit);
      expect(list.length, equals(10));
    });

    test('13. Command: "Okunmamış bildirimleri oku"', () async {
      await repository.addNotification(JarvisNotification(
        id: 'n_unread_1',
        packageName: 'com.whatsapp',
        applicationName: 'WhatsApp',
        title: 'Fatma',
        text: 'Günaydın',
        isRead: false,
        timestamp: DateTime(2026, 7, 22, 8, 0),
      ));

      final response = await service.processNotificationCommand('Okunmamış bildirimleri oku');
      expect(response, contains('Fatma'));

      // Check marked as read
      final unreadAfter = await repository.getNotifications(unreadOnly: true);
      expect(unreadAfter.length, equals(0));
    });
  });
}
