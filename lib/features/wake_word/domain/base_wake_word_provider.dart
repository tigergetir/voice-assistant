import '../models/wake_word_config.dart';

abstract class BaseWakeWordProvider {
  String get providerName;

  Future<void> initialize(WakeWordConfig config);

  Future<void> startListening(void Function(String keyword) onDetected);

  Future<void> stopListening();

  Future<void> dispose();
}
