import 'package:equatable/equatable.dart';

enum VoiceSessionStatus {
  active('Aktif'),
  completed('Tamamlandı'),
  cancelled('İptal Edildi'),
  error('Hata');

  final String label;
  const VoiceSessionStatus(this.label);
}

class VoiceSession extends Equatable {
  final String sessionId;
  final DateTime startTime;
  final DateTime? endTime;
  final String recognizedText;
  final double confidence;
  final String language;
  final Duration processingTime;
  final VoiceSessionStatus status;

  const VoiceSession({
    required this.sessionId,
    required this.startTime,
    this.endTime,
    this.recognizedText = '',
    this.confidence = 0.0,
    this.language = 'tr_TR',
    this.processingTime = Duration.zero,
    this.status = VoiceSessionStatus.active,
  });

  VoiceSession copyWith({
    String? sessionId,
    DateTime? startTime,
    DateTime? endTime,
    String? recognizedText,
    double? confidence,
    String? language,
    Duration? processingTime,
    VoiceSessionStatus? status,
  }) {
    return VoiceSession(
      sessionId: sessionId ?? this.sessionId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      recognizedText: recognizedText ?? this.recognizedText,
      confidence: confidence ?? this.confidence,
      language: language ?? this.language,
      processingTime: processingTime ?? this.processingTime,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
        sessionId,
        startTime,
        endTime,
        recognizedText,
        confidence,
        language,
        processingTime,
        status,
      ];
}
