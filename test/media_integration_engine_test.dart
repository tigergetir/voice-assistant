import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import 'package:jarvis/features/integrations/media/domain/parser/media_command_parser.dart';
import 'package:jarvis/features/integrations/media/domain/platform/media_session_platform_service.dart';
import 'package:jarvis/features/integrations/media/domain/registry/media_app_registry.dart';
import 'package:jarvis/features/integrations/media/domain/services/media_engine_service.dart';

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
  group('Sprint 27 - Media Integration Pack Unit Tests', () {
    late EventBus eventBus;
    late MediaAppRegistry registry;
    late MediaSessionPlatformService platformService;
    late MockPlatformLauncher mockLauncher;
    late MediaEngineService service;

    setUp(() {
      eventBus = EventBus();
      registry = MediaAppRegistry();
      platformService = MediaSessionPlatformService();
      mockLauncher = MockPlatformLauncher();
      service = MediaEngineService(eventBus, registry, platformService, mockLauncher);
    });

    test('1. MediaCommandParser parses Play command', () {
      final match = MediaCommandParser.parse("Müziği oynat");
      expect(match, isNotNull);
      expect(match!.action, equals('play'));
    });

    test('2. MediaCommandParser parses Pause command', () {
      final match = MediaCommandParser.parse("Müziği durdur");
      expect(match, isNotNull);
      expect(match!.action, equals('pause'));
    });

    test('3. MediaCommandParser parses Next Track command', () {
      final match = MediaCommandParser.parse("Sonraki şarkıya geç");
      expect(match, isNotNull);
      expect(match!.action, equals('nextTrack'));
    });

    test('4. MediaCommandParser parses Previous Track command', () {
      final match = MediaCommandParser.parse("Önceki şarkıya dön");
      expect(match, isNotNull);
      expect(match!.action, equals('previousTrack'));
    });

    test('5. MediaCommandParser parses Spotify Launch command', () {
      final match = MediaCommandParser.parse("Spotify'ı aç");
      expect(match, isNotNull);
      expect(match!.action, equals('launchApp'));
      expect(match.params['appName'], equals('Spotify'));
    });

    test('6. MediaCommandParser parses YouTube Music Launch command', () {
      final match = MediaCommandParser.parse("YouTube Music'i aç");
      expect(match, isNotNull);
      expect(match!.action, equals('launchApp'));
      expect(match.params['appName'], equals('YouTube Music'));
    });

    test('7. MediaCommandParser parses VLC Launch command', () {
      final match = MediaCommandParser.parse("VLC'de videoyu aç");
      expect(match, isNotNull);
      expect(match!.action, equals('launchApp'));
      expect(match.params['appName'], equals('VLC'));
    });

    test('8. MediaEngineService executes Play command and publishes event', () async {
      final result = await service.processCommandText("Müziği oynat");
      expect(result.success, isTrue);
      expect(service.playbackState, equals('PLAYING'));
      expect(eventBus.lastEvent?.eventType, equals(JarvisEventType.playbackStarted));
    });

    test('9. MediaEngineService executes Pause command and publishes event', () async {
      final result = await service.processCommandText("Müziği durdur");
      expect(result.success, isTrue);
      expect(service.playbackState, equals('PAUSED'));
      expect(eventBus.lastEvent?.eventType, equals(JarvisEventType.playbackPaused));
    });

    test('10. MediaEngineService launches YouTube Music and updates active app', () async {
      final result = await service.processCommandText("YouTube Music'i aç");
      expect(result.success, isTrue);
      expect(service.activeApp?.applicationName, equals('YouTube Music'));
      expect(eventBus.lastEvent?.eventType, equals(JarvisEventType.mediaAppOpened));
    });
  });
}
