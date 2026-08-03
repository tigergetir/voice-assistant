import 'package:equatable/equatable.dart';

class WakeWordConfig extends Equatable {
  final String wakeWord;
  final String language;
  final double sensitivity;
  final Duration cooldownDuration;
  final bool enabled;

  const WakeWordConfig({
    this.wakeWord = 'Jarvis',
    this.language = 'tr-TR',
    this.sensitivity = 0.7,
    this.cooldownDuration = const Duration(seconds: 2),
    this.enabled = true,
  });

  WakeWordConfig copyWith({
    String? wakeWord,
    String? language,
    double? sensitivity,
    Duration? cooldownDuration,
    bool? enabled,
  }) {
    return WakeWordConfig(
      wakeWord: wakeWord ?? this.wakeWord,
      language: language ?? this.language,
      sensitivity: sensitivity ?? this.sensitivity,
      cooldownDuration: cooldownDuration ?? this.cooldownDuration,
      enabled: enabled ?? this.enabled,
    );
  }

  @override
  List<Object?> get props => [
    wakeWord,
    language,
    sensitivity,
    cooldownDuration,
    enabled,
  ];
}
