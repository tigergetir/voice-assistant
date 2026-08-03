import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import 'package:jarvis/features/integrations/telegram/domain/parser/telegram_command_parser.dart';
import 'package:jarvis/features/integrations/telegram/domain/services/telegram_engine_service.dart';

class MockPlatformLauncher extends PlatformIntentLauncher {
  bool launched = false;
  String? lastUri;
  String? lastPackage;

  MockPlatformLauncher();

  @override
  Future<bool> launchUri(String uriString, {String? fallbackUrl}) async {
    launched = true;
    lastUri = uriString;
    return true;
  }

  @override
  Future<bool> launchAppPackage(String packageName, {String? storeUrl}) async {
    launched = true;
    lastPackage = packageName;
    return true;
  }
}

void main() {
  group('Sprint 26 - Telegram Integration Pack Unit Tests', () {
    late EventBus eventBus;
    late MockPlatformLauncher mockLauncher;
    late TelegramEngineService service;

    setUp(() {
      eventBus = EventBus();
      mockLauncher = MockPlatformLauncher();
      service = TelegramEngineService(eventBus, mockLauncher);
    });

    test('1. TelegramCommandParser parses Launch command', () {
      final match = TelegramCommandParser.parse("Telegram'ı aç");
      expect(match, isNotNull);
      expect(match!.action, equals('launch'));
    });

    test('2. TelegramCommandParser parses Open Chat command', () {
      final match = TelegramCommandParser.parse("Telegram'da Ahmet ile sohbeti aç");
      expect(match, isNotNull);
      expect(match!.action, equals('openChat'));
      expect(match.params['contactName'], equals('ahmet'));
    });

    test('3. TelegramCommandParser parses Open Channel command', () {
      final match = TelegramCommandParser.parse("Telegram kanalını aç");
      expect(match, isNotNull);
      expect(match!.action, equals('openChannel'));
    });

    test('4. TelegramCommandParser parses Share Text command', () {
      final match = TelegramCommandParser.parse("Bu metni Telegram'da paylaş");
      expect(match, isNotNull);
      expect(match!.action, equals('shareText'));
    });

    test('5. TelegramCommandParser parses Share Image command', () {
      final match = TelegramCommandParser.parse("Bu resmi Telegram'da paylaş");
      expect(match, isNotNull);
      expect(match!.action, equals('shareImage'));
    });

    test('6. TelegramCommandParser parses Share PDF command', () {
      final match = TelegramCommandParser.parse("Bu PDF'yi Telegram'da paylaş");
      expect(match, isNotNull);
      expect(match!.action, equals('shareFile'));
      expect(match.params['fileType'], equals('PDF'));
    });

    test('7. TelegramEngineService executes Launch command and publishes event', () async {
      final result = await service.processCommandText("Telegram'ı aç");
      expect(result.success, isTrue);
      expect(service.infoModel.lastLaunch, isNotNull);
      expect(eventBus.lastEvent?.eventType, equals(JarvisEventType.telegramOpened));
    });

    test('8. TelegramEngineService executes Share Text and publishes event', () async {
      final result = await service.processCommandText("Bu metni Telegram'da paylaş");
      expect(result.success, isTrue);
      expect(service.infoModel.lastShare, isNotNull);
      expect(eventBus.lastEvent?.eventType, equals(JarvisEventType.shareCompleted));
    });

    test('9. TelegramEngineService executes Open Channel via Deep Link', () async {
      final result = await service.processCommandText("Telegram kanalını aç");
      expect(result.success, isTrue);
      expect(mockLauncher.lastUri, contains('tg://resolve?domain=telegram'));
    });
  });
}
