import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import 'package:jarvis/features/integrations/whatsapp/domain/parser/whatsapp_command_parser.dart';
import 'package:jarvis/features/integrations/whatsapp/domain/services/whatsapp_engine_service.dart';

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
  group('Sprint 25 - WhatsApp Integration Pack Unit Tests', () {
    late EventBus eventBus;
    late MockPlatformLauncher mockLauncher;
    late WhatsAppEngineService service;

    setUp(() {
      eventBus = EventBus();
      mockLauncher = MockPlatformLauncher();
      service = WhatsAppEngineService(eventBus, mockLauncher);
    });

    test('1. WhatsAppCommandParser parses Launch command', () {
      final match = WhatsAppCommandParser.parse("WhatsApp'ı aç");
      expect(match, isNotNull);
      expect(match!.action, equals('launch'));
    });

    test('2. WhatsAppCommandParser parses Open Chat by Contact command', () {
      final match = WhatsAppCommandParser.parse("Ahmet ile WhatsApp sohbetini aç");
      expect(match, isNotNull);
      expect(match!.action, equals('openChat'));
      expect(match.params['contactName'], equals('ahmet'));
    });

    test('3. WhatsAppCommandParser parses Open Chat by Phone Number command', () {
      final match = WhatsAppCommandParser.parse("905551234567 numarasıyla WhatsApp sohbeti aç");
      expect(match, isNotNull);
      expect(match!.action, equals('openNumber'));
      expect(match.params['phoneNumber'], equals('905551234567'));
    });

    test('4. WhatsAppCommandParser parses Share Text command', () {
      final match = WhatsAppCommandParser.parse("Bu metni WhatsApp'ta paylaş");
      expect(match, isNotNull);
      expect(match!.action, equals('shareText'));
    });

    test('5. WhatsAppCommandParser parses Share Image command', () {
      final match = WhatsAppCommandParser.parse("Bu resmi WhatsApp'tan paylaş");
      expect(match, isNotNull);
      expect(match!.action, equals('shareImage'));
    });

    test('6. WhatsAppCommandParser parses Share PDF command', () {
      final match = WhatsAppCommandParser.parse("Bu PDF'yi WhatsApp'ta paylaş");
      expect(match, isNotNull);
      expect(match!.action, equals('shareFile'));
      expect(match.params['fileType'], equals('PDF'));
    });

    test('7. WhatsAppEngineService executes Launch command and publishes event', () async {
      final result = await service.processCommandText("WhatsApp'ı aç");
      expect(result.success, isTrue);
      expect(service.infoModel.lastLaunch, isNotNull);
      expect(eventBus.lastEvent?.eventType, equals(JarvisEventType.whatsAppOpened));
    });

    test('8. WhatsAppEngineService executes Share Text and publishes event', () async {
      final result = await service.processCommandText("Bu metni WhatsApp'ta paylaş");
      expect(result.success, isTrue);
      expect(service.infoModel.lastShare, isNotNull);
      expect(eventBus.lastEvent?.eventType, equals(JarvisEventType.shareCompleted));
    });
  });
}
