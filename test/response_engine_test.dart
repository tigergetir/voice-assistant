import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/command/entities/command_analysis_result.dart';
import 'package:jarvis/features/response/entities/response_status.dart';
import 'package:jarvis/features/response/services/response_engine_service.dart';
import 'package:jarvis/features/response/services/tts_service.dart';

class MockTtsService extends TtsService {
  @override
  Future<void> onInit() async {}

  @override
  Future<void> speak(String text) async {}

  @override
  Future<void> stop() async {}
}

void main() {
  late ResponseEngineService responseEngineService;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final mockTts = MockTtsService();
    responseEngineService = ResponseEngineService(mockTts);
    await responseEngineService.init();
  });

  group('Response Engine v1 Unit Tests', () {
    test('Generates response under 50ms performance threshold', () {
      final analysis = const CommandAnalysisResult(
        intentCode: 'GET_TIME',
        intentLabel: 'Saat Kaç',
        commandName: 'TimeCommand',
        confidence: 0.99,
        originalText: 'Saat kaç',
        normalizedText: 'saat kac',
        parameters: {},
        executionTime: Duration(milliseconds: 2),
      );

      final response = responseEngineService.generateResponse(analysis);

      expect(response.executionTime.inMilliseconds, lessThan(50));
      expect(response.message.toLowerCase(), contains('saat'));
      expect(response.status, ResponseStatus.success);
    });

    test('Fills dynamic placeholders {application} for OPEN_APP', () {
      final analysis = const CommandAnalysisResult(
        intentCode: 'OPEN_APP',
        intentLabel: 'Uygulama Aç',
        commandName: 'OpenAppCommand',
        confidence: 0.95,
        originalText: 'Spotify aç',
        normalizedText: 'spotify ac',
        parameters: {'app': 'Spotify'},
        executionTime: Duration(milliseconds: 3),
      );

      final response = responseEngineService.generateResponse(analysis);

      expect(response.message, contains('Spotify'));
      expect(response.status, ResponseStatus.success);
    });

    test('Fills dynamic placeholders {date} for GET_DATE', () {
      final analysis = const CommandAnalysisResult(
        intentCode: 'GET_DATE',
        intentLabel: 'Tarih Nedir',
        commandName: 'DateCommand',
        confidence: 0.98,
        originalText: 'Bugün günlerden ne',
        normalizedText: 'bugun gunlerden ne',
        parameters: {},
        executionTime: Duration(milliseconds: 2),
      );

      final response = responseEngineService.generateResponse(analysis);

      expect(response.message, isNotEmpty);
      expect(response.status, ResponseStatus.success);
    });

    test('Handles UNKNOWN intent with fallback warning/unknown status', () {
      final analysis = CommandAnalysisResult.unknown(
        originalText: 'xyz 123',
        normalizedText: 'xyz 123',
      );

      final response = responseEngineService.generateResponse(analysis);

      expect(response.status, ResponseStatus.unknown);
      expect(response.message, isNotEmpty);
    });
  });
}
