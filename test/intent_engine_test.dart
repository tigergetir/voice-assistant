import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/core/bus/event_bus.dart';
import 'package:jarvis/core/events/jarvis_event_type.dart';
import 'package:jarvis/core/health/health_state.dart';
import 'package:jarvis/features/app_integration/domain/platform/platform_intent_launcher.dart';
import 'package:jarvis/features/app_integration/domain/registry/app_registry.dart';
import 'package:jarvis/features/intent_engine/domain/entities/intent_priority.dart';
import 'package:jarvis/features/intent_engine/domain/entities/intent_type.dart';
import 'package:jarvis/features/intent_engine/domain/parser/intent_parser.dart';
import 'package:jarvis/features/intent_engine/domain/registry/deep_link_registry.dart';
import 'package:jarvis/features/intent_engine/domain/router/intent_router.dart';
import 'package:jarvis/features/intent_engine/domain/services/intent_engine.dart';
import 'package:jarvis/features/intent_engine/domain/services/intent_engine_service.dart';

class MockPlatformLauncher extends PlatformIntentLauncher {
  bool launched = false;
  String? lastUri;
  String? lastPackage;

  MockPlatformLauncher();

  @override
  Future<bool> launchUri(String uri, {String? fallbackUrl}) async {
    launched = true;
    lastUri = uri;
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
  group('Sprint 24 - Intent Intelligence Engine Unit Tests', () {
    late AppRegistry appRegistry;
    late DeepLinkRegistry deepLinkRegistry;
    late EventBus eventBus;
    late IntentRouter router;
    late IntentEngineService service;
    late IntentEngine engine;
    late MockPlatformLauncher mockLauncher;

    setUp(() async {
      mockLauncher = MockPlatformLauncher();
      appRegistry = AppRegistry(mockLauncher);
      deepLinkRegistry = DeepLinkRegistry();
      eventBus = EventBus();
      router = IntentRouter(deepLinkRegistry, mockLauncher);
      service = IntentEngineService(appRegistry, deepLinkRegistry, router, eventBus);
      engine = IntentEngine(service);

      await engine.initialize();
      await engine.start();
    });

    tearDown(() async {
      await engine.stop();
      await engine.dispose();
    });

    test('1. IntentParser correctly parses Spotify command', () {
      final parsed = IntentParser.parse("Spotify'da rock müzik aç");
      expect(parsed, isNotNull);
      expect(parsed!.intentType, equals(IntentType.media));
      expect(parsed.packageName, equals('com.spotify.music'));
      expect(parsed.params['query'], equals('rock müzik'));
    });

    test('2. IntentParser correctly parses YouTube search command', () {
      final parsed = IntentParser.parse("YouTube'da Flutter eğitimi ara");
      expect(parsed, isNotNull);
      expect(parsed!.intentType, equals(IntentType.voiceSearch));
      expect(parsed.packageName, equals('com.google.android.youtube'));
      expect(parsed.params['query'], equals('Flutter eğitimi'));
    });

    test('3. IntentParser correctly parses Google Maps navigation command', () {
      final parsed = IntentParser.parse("Google Maps'te eve git");
      expect(parsed, isNotNull);
      expect(parsed!.intentType, equals(IntentType.navigation));
      expect(parsed.packageName, equals('com.google.android.apps.maps'));
      expect(parsed.params['destination'], equals('eve'));
    });

    test('4. IntentEngineService routes Deep Link and updates metrics', () async {
      final result = await service.processCommandText("Spotify'da rock müzik aç");
      expect(result, isNotNull);
      expect(result!.success, isTrue);
      expect(result.priorityUsed, equals(IntentPriority.deepLink));
      expect(service.totalIntents, equals(1));
      expect(service.successfulIntents, equals(1));
      expect(eventBus.lastEvent?.eventType, equals(JarvisEventType.intentExecuted));
    });

    test('5. IntentEngineService routes Implicit Settings Intent', () async {
      final result = await service.processCommandText("Bluetooth ayarlarını aç");
      expect(result, isNotNull);
      expect(result!.success, isTrue);
      expect(result.intentType, equals(IntentType.bluetooth));
      expect(result.priorityUsed, equals(IntentPriority.implicitIntent));
    });

    test('6. IntentEngineService routes Web Browser Fallback for uninstalled app or open URL', () async {
      final result = await service.processCommandText("Chrome'da GitHub'ı aç");
      expect(result, isNotNull);
      expect(result!.success, isTrue);
      expect(service.totalIntents, equals(1));
    });

    test('7. IntentEngine health check returns HEALTHY state', () {
      final health = engine.getHealth();
      expect(health, equals(HealthState.healthy));
    });
  });
}
