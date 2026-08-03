import 'package:equatable/equatable.dart';

class VoiceState extends Equatable {
  final bool isListening;
  final String recognizedText;
  final bool isFinalResult;
  final double confidence;
  final bool hasPermission;
  final String? errorMessage;

  const VoiceState({
    this.isListening = false,
    this.recognizedText = '',
    this.isFinalResult = false,
    this.confidence = 0.0,
    this.hasPermission = false,
    this.errorMessage,
  });

  factory VoiceState.initial() {
    return const VoiceState();
  }

  VoiceState copyWith({
    bool? isListening,
    String? recognizedText,
    bool? isFinalResult,
    double? confidence,
    bool? hasPermission,
    String? errorMessage,
  }) {
    return VoiceState(
      isListening: isListening ?? this.isListening,
      recognizedText: recognizedText ?? this.recognizedText,
      isFinalResult: isFinalResult ?? this.isFinalResult,
      confidence: confidence ?? this.confidence,
      hasPermission: hasPermission ?? this.hasPermission,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        isListening,
        recognizedText,
        isFinalResult,
        confidence,
        hasPermission,
        errorMessage,
      ];
}
