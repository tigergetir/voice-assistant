import 'package:equatable/equatable.dart';

class CommandAnalysisResult extends Equatable {
  final String intentCode;
  final String intentLabel;
  final String commandName;
  final double confidence; // 0.0 to 1.0
  final String originalText;
  final String normalizedText;
  final Map<String, dynamic> parameters;
  final Duration executionTime;

  const CommandAnalysisResult({
    required this.intentCode,
    required this.intentLabel,
    required this.commandName,
    required this.confidence,
    required this.originalText,
    required this.normalizedText,
    required this.parameters,
    required this.executionTime,
  });

  factory CommandAnalysisResult.unknown({
    required String originalText,
    required String normalizedText,
    Duration executionTime = Duration.zero,
  }) {
    return CommandAnalysisResult(
      intentCode: 'UNKNOWN',
      intentLabel: 'Tanımlanamadı',
      commandName: 'UnknownCommand',
      confidence: 0.0,
      originalText: originalText,
      normalizedText: normalizedText,
      parameters: const {},
      executionTime: executionTime,
    );
  }

  @override
  List<Object?> get props => [
        intentCode,
        intentLabel,
        commandName,
        confidence,
        originalText,
        normalizedText,
        parameters,
        executionTime,
      ];
}
