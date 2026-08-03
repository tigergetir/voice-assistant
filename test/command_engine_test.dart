import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/command/entities/command_intent.dart';
import 'package:jarvis/features/command/parser/command_parser.dart';
import 'package:jarvis/features/command/services/command_engine_service.dart';

void main() {
  late CommandEngineService engineService;

  setUp(() async {
    engineService = CommandEngineService();
    await engineService.init();
  });

  group('Command Engine v1 Unit Tests', () {
    test('CommandParser normalizes Turkish characters and punctuation', () {
      expect(CommandParser.normalize("Spotify'ı Aç!"), 'spotify i ac');
      expect(CommandParser.normalize("Bugün Günlerden Ne?"), 'bugun gunlerden ne');
    });

    test('Parses "Spotify aç" as OPEN_APP with app parameter Spotify', () {
      final result = engineService.analyzeCommand('Spotify aç');
      expect(result.intentCode, CommandIntent.openApp.code);
      expect(result.parameters['app'], 'Spotify');
      expect(result.confidence, greaterThan(0.9));
    });

    test('Parses "YouTube aç" as OPEN_APP with app parameter YouTube', () {
      final result = engineService.analyzeCommand('YouTube aç');
      expect(result.intentCode, CommandIntent.openApp.code);
      expect(result.parameters['app'], 'YouTube');
      expect(result.confidence, greaterThan(0.9));
    });

    test('Parses "Chrome aç" as OPEN_APP with app parameter Chrome', () {
      final result = engineService.analyzeCommand('Chrome aç');
      expect(result.intentCode, CommandIntent.openApp.code);
      expect(result.parameters['app'], 'Chrome');
      expect(result.confidence, greaterThan(0.9));
    });

    test('Parses "Saat kaç" as GET_TIME', () {
      final result = engineService.analyzeCommand('Saat kaç');
      expect(result.intentCode, CommandIntent.getTime.code);
      expect(result.confidence, greaterThan(0.9));
    });

    test('Parses "Bugün günlerden ne" as GET_DATE', () {
      final result = engineService.analyzeCommand('Bugün günlerden ne');
      expect(result.intentCode, CommandIntent.getDate.code);
      expect(result.confidence, greaterThan(0.9));
    });

    test('Parses "Kamerayı aç" as OPEN_CAMERA', () {
      final result = engineService.analyzeCommand('Kamerayı aç');
      expect(result.intentCode, CommandIntent.openCamera.code);
      expect(result.confidence, greaterThan(0.9));
    });

    test('Parses "Feneri aç" as FLASHLIGHT_ON', () {
      final result = engineService.analyzeCommand('Feneri aç');
      expect(result.intentCode, CommandIntent.flashlightOn.code);
      expect(result.parameters['state'], 'ON');
      expect(result.confidence, greaterThan(0.9));
    });

    test('Parses "Feneri kapat" as FLASHLIGHT_OFF', () {
      final result = engineService.analyzeCommand('Feneri kapat');
      expect(result.parameters['state'], 'OFF');
      expect(result.confidence, greaterThan(0.9));
    });

    test('Parses unmatched random text as UNKNOWN', () {
      final result = engineService.analyzeCommand('xyz abc 123');
      expect(result.intentCode, CommandIntent.unknown.code);
    });
  });
}
