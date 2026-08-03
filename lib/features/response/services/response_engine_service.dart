import '../../../core/base/base_service.dart';
import '../../../core/utils/logger/app_logger.dart';
import '../../command/entities/command_analysis_result.dart';
import '../entities/response_entity.dart';
import '../entities/response_status.dart';
import '../templates/response_builder.dart';
import '../templates/response_template_repository.dart';
import 'tts_service.dart';

class ResponseEngineService extends BaseService {
  final ResponseTemplateRepository _templateRepository = ResponseTemplateRepository();
  final TtsService _ttsService;

  ResponseEngineService(this._ttsService);

  @override
  Future<void> onInit() async {
    await _ttsService.init();
    AppLogger.info('ResponseEngineService initialized successfully.');
  }

  ResponseEntity generateResponse(CommandAnalysisResult analysisResult) {
    final stopwatch = Stopwatch()..start();

    final template = _templateRepository.getRandomTemplate(analysisResult.intentCode);
    final formattedMessage = ResponseBuilder.buildResponse(
      template: template,
      parameters: analysisResult.parameters,
    );

    ResponseStatus status;
    if (analysisResult.intentCode == 'UNKNOWN') {
      status = ResponseStatus.unknown;
    } else if (analysisResult.confidence >= 0.85) {
      status = ResponseStatus.success;
    } else {
      status = ResponseStatus.warning;
    }

    stopwatch.stop();

    final response = ResponseEntity(
      message: formattedMessage,
      displayMessage: formattedMessage,
      speakMessage: formattedMessage,
      intentCode: analysisResult.intentCode,
      confidence: analysisResult.confidence,
      executionTime: stopwatch.elapsed,
      status: status,
    );

    AppLogger.info(
      'Response Engine generated in ${stopwatch.elapsedMicroseconds}µs (${stopwatch.elapsedMilliseconds}ms): "${response.message}"',
    );

    // Automatically trigger speech output
    _ttsService.speak(response.speakMessage);

    return response;
  }
}
