import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/media/data/repository/media_repository_impl.dart';
import 'package:jarvis/features/media/domain/entities/audio_stream_type.dart';
import 'package:jarvis/features/media/domain/entities/media_query_payload.dart';
import 'package:jarvis/features/media/domain/parser/media_parser.dart';
import 'package:jarvis/features/media/domain/platform/media_platform_service.dart';
import 'package:jarvis/features/media/domain/services/media_engine_service.dart';
import 'package:jarvis/features/permission/handlers/base_permission_handler.dart';
import 'package:jarvis/features/permission/models/jarvis_permission.dart';
import 'package:jarvis/features/permission/models/jarvis_permission_status.dart';
import 'package:jarvis/features/permission/repository/permission_repository.dart';
import 'package:jarvis/features/permission/services/permission_engine.dart';

class TestMediaPermissionHandler extends BasePermissionHandler {
  JarvisPermissionStatus mockStatus;

  TestMediaPermissionHandler([this.mockStatus = JarvisPermissionStatus.granted]);

  @override
  JarvisPermission get permission => JarvisPermission.notification;

  @override
  Future<JarvisPermissionStatus> checkStatus() async => mockStatus;

  @override
  Future<JarvisPermissionStatus> requestPermission() async => mockStatus;
}

class TestMediaPlatformService extends MediaPlatformServiceImpl {
  final List<String> keyEventsSent = [];
  final List<Map<String, dynamic>> volumeCalls = [];

  @override
  Future<bool> sendMediaKeyEvent(String keyAction) async {
    keyEventsSent.add(keyAction);
    return true;
  }

  @override
  Future<bool> setSystemVolume(int percent, AudioStreamType streamType) async {
    volumeCalls.add({'percent': percent, 'stream': streamType.name});
    return true;
  }
}

void main() {
  late MediaRepositoryImpl repository;
  late TestMediaPlatformService platformService;
  late PermissionRepository permissionRepository;
  late PermissionEngine permissionEngine;
  late MediaEngineService service;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    repository = MediaRepositoryImpl();
    platformService = TestMediaPlatformService();

    permissionRepository = PermissionRepository();
    permissionEngine = PermissionEngine(repository: permissionRepository);
    permissionEngine.registerHandler(TestMediaPermissionHandler(JarvisPermissionStatus.granted));
    permissionRepository.updateStatus(JarvisPermission.notification, JarvisPermissionStatus.granted);
    await permissionEngine.initialize();

    service = MediaEngineService(
      repository: repository,
      platformService: platformService,
      permissionEngine: permissionEngine,
    );
    await service.init();
  });

  group('Sprint 19 - Media Engine Unit Tests', () {
    test('1. MediaParser extracts actions, volume levels, and stream types correctly', () {
      final p1 = MediaParser.parse("Müziği durdur.");
      expect(p1.actionType, equals(MediaActionType.pause));

      final p2 = MediaParser.parse("Müziği oynat.");
      expect(p2.actionType, equals(MediaActionType.play));

      final p3 = MediaParser.parse("Sonraki şarkıya geç.");
      expect(p3.actionType, equals(MediaActionType.nextTrack));

      final p4 = MediaParser.parse("Önceki şarkıya dön.");
      expect(p4.actionType, equals(MediaActionType.previousTrack));

      final p5 = MediaParser.parse("Sesi yüzde elli yap.");
      expect(p5.actionType, equals(MediaActionType.setVolume));
      expect(p5.targetVolumePercent, equals(50));

      final p6 = MediaParser.parse("Sesi kıs.");
      expect(p6.actionType, equals(MediaActionType.volumeDown));

      final p7 = MediaParser.parse("Sesi aç.");
      expect(p7.actionType, equals(MediaActionType.volumeUp));

      final p8 = MediaParser.parse("Spotify'ı oynat.");
      expect(p8.actionType, equals(MediaActionType.playApp));
      expect(p8.targetApp, equals('Spotify'));
    });

    test('2. Volume increase ("Sesi aç.")', () async {
      await repository.updateVolume(40);
      final result = await service.processMediaCommand("Sesi aç.");

      expect(result.success, isTrue);
      expect(result.responseMessage, contains('55'));
      final state = await repository.getMediaState();
      expect(state.volume, equals(55));
    });

    test('3. Volume decrease ("Sesi kıs.")', () async {
      await repository.updateVolume(50);
      final result = await service.processMediaCommand("Sesi kıs.");

      expect(result.success, isTrue);
      expect(result.responseMessage, contains('35'));
      final state = await repository.getMediaState();
      expect(state.volume, equals(35));
    });

    test('4. Percentage volume setting ("Sesi yüzde elli yap.")', () async {
      final result = await service.processMediaCommand("Sesi yüzde elli yap.");

      expect(result.success, isTrue);
      expect(result.responseMessage, contains('%50'));
      final state = await repository.getMediaState();
      expect(state.volume, equals(50));
    });

    test('5. Music playback pause ("Müziği durdur.")', () async {
      final result = await service.processMediaCommand("Müziği durdur.");

      expect(result.success, isTrue);
      expect(result.responseMessage, contains('duraklatıldı'));
      expect(platformService.keyEventsSent, contains('pause'));
      final state = await repository.getMediaState();
      expect(state.isPlaying, isFalse);
    });

    test('6. Music playback resume ("Müziği oynat.")', () async {
      final result = await service.processMediaCommand("Müziği oynat.");

      expect(result.success, isTrue);
      expect(result.responseMessage, contains('oynatılıyor'));
      expect(platformService.keyEventsSent, contains('play'));
      final state = await repository.getMediaState();
      expect(state.isPlaying, isTrue);
    });

    test('7. Target app playback ("Spotify\'ı oynat.")', () async {
      final result = await service.processMediaCommand("Spotify'ı oynat.");

      expect(result.success, isTrue);
      expect(result.responseMessage, contains('Spotify'));
      final state = await repository.getMediaState();
      expect(state.applicationName, equals('Spotify'));
      expect(state.isPlaying, isTrue);
    });

    test('8. Permission missing simulation', () async {
      permissionRepository.updateStatus(JarvisPermission.notification, JarvisPermissionStatus.denied);
      permissionEngine.registerHandler(TestMediaPermissionHandler(JarvisPermissionStatus.denied));

      final result = await service.processMediaCommand("Müziği oynat.");

      expect(result.success, isFalse);
      expect(result.status, equals('PERMISSION_DENIED'));
      expect(result.responseMessage, contains('bildirim izni gereklidir'));

      // Reset back to granted
      permissionRepository.updateStatus(JarvisPermission.notification, JarvisPermissionStatus.granted);
      permissionEngine.registerHandler(TestMediaPermissionHandler(JarvisPermissionStatus.granted));
    });
  });
}
