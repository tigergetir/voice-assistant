import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/features/app_integration/domain/entities/app_integration_action.dart';
import 'package:jarvis/features/app_integration/domain/handlers/impl/whatsapp_handler.dart';
import 'package:jarvis/features/app_integration/domain/parser/app_command_parser.dart';
import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import 'package:jarvis/features/app_integration/domain/registry/app_registry.dart';
import 'package:jarvis/features/app_integration/domain/services/application_integration_engine.dart';
import 'package:jarvis/features/app_integration/domain/services/application_integration_engine_service.dart';
import 'package:jarvis/features/app_integration/domain/services/share_engine_service.dart';

class MockPlatformLauncher extends PlatformIntentLauncher {
  bool launched = false;
  String? lastUri;
  String? lastFallback;

  @override
  Future<bool> launchUri(String uriString, {String? fallbackUrl}) async {
    launched = true;
    lastUri = uriString;
    lastFallback = fallbackUrl;
    return true;
  }

  @override
  Future<bool> launchAppPackage(String packageName, {String? storeUrl}) async {
    launched = true;
    lastUri = 'android-app://$packageName';
    return true;
  }
}

void main() {
  group('Sprint 23 - Application Integration Platform Unit Tests', () {
    late AppRegistry registry;
    late ShareEngineService shareEngine;
    late EventBus eventBus;
    late AppIntegrationEngineService service;
    late ApplicationIntegrationEngine engine;
    late MockPlatformLauncher mockLauncher;

    setUp(() async {
      mockLauncher = MockPlatformLauncher();
      registry = AppRegistry(mockLauncher);
      eventBus = EventBus();
      shareEngine = ShareEngineService(eventBus, mockLauncher);
      service = AppIntegrationEngineService(registry, shareEngine, eventBus);
      engine = ApplicationIntegrationEngine(service);

      await engine.initialize();
      await engine.start();
    });

    tearDown(() async {
      await engine.stop();
      await engine.dispose();
    });

    test('1. AppRegistry registers all 22 required applications', () {
      expect(registry.handlersCount, equals(22));
      expect(registry.installedAppsCount, equals(22));
      expect(registry.supportedIntegrationsCount, equals(22));
      expect(registry.getHandler('com.whatsapp'), isNotNull);
      expect(registry.getHandler('com.spotify.music'), isNotNull);
      expect(registry.getHandler('YouTube'), isNotNull);
    });

    test('2. AppCommandParser extracts commands and parameters correctly', () {
      final waMatch = AppCommandParser.parse("WhatsApp'ı aç");
      expect(waMatch, isNotNull);
      expect(waMatch!.packageName, equals('com.whatsapp'));
      expect(waMatch.action, equals(AppIntegrationAction.launchApp));

      final ytMatch = AppCommandParser.parse("YouTube'da LoFi müzik ara");
      expect(ytMatch, isNotNull);
      expect(ytMatch!.packageName, equals('com.google.android.youtube'));
      expect(ytMatch.action, equals(AppIntegrationAction.search));
      expect(ytMatch.params['query'], contains('LoFi müzik'));

      final mapsMatch = AppCommandParser.parse("Google Maps'te eve git");
      expect(mapsMatch, isNotNull);
      expect(mapsMatch!.packageName, equals('com.google.android.apps.maps'));
      expect(mapsMatch.action, equals(AppIntegrationAction.openLocation));

      final nullMatch = AppCommandParser.parse("Bilinmeyen bir komut");
      expect(nullMatch, isNull);
    });

    test('3. WhatsAppIntegrationHandler executes openChat action', () async {
      final handler = WhatsAppIntegrationHandler(mockLauncher);
      await handler.initialize();

      final result = await handler.execute(
        AppIntegrationAction.openChat,
        {'phone': '905551234567', 'text': 'Merhaba'},
      );

      expect(result.success, isTrue);
      expect(result.packageName, equals('com.whatsapp'));
      expect(mockLauncher.launched, isTrue);
      expect(mockLauncher.lastUri, contains('905551234567'));
    });

    test('4. AppIntegrationEngineService processes natural text commands and publishes events', () async {
      final result = await service.processCommandText("Spotify'ı aç");
      expect(result, isNotNull);
      expect(result!.success, isTrue);
      expect(service.lastOpenedAppName, equals('Spotify'));
      expect(
        eventBus.lastEvent?.eventType == JarvisEventType.appLaunched ||
            eventBus.lastEvent?.eventType == JarvisEventType.deepLinkOpened,
        isTrue,
      );
    });

    test('5. ShareEngineService dispatches text and file share events', () async {
      final success = await shareEngine.shareText('Hello JARVIS!', targetPackage: 'com.whatsapp');
      expect(success, isTrue);
      expect(eventBus.lastEvent?.eventType, equals(JarvisEventType.shareStarted));
    });

    test('6. ApplicationIntegrationEngine reports healthy lifecycle state', () {
      expect(engine.getHealth().code, equals('HEALTHY'));
    });
  });
}
