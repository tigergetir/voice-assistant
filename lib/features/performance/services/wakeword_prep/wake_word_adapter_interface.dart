abstract class IWakeWordAdapter {
  String get adapterName;
  bool get isModelLoaded;
  Future<bool> initializeModel(String modelPath);
  Future<void> startKeywordDetection();
  Future<void> stopKeywordDetection();
  Stream<String> get onKeywordDetected;
  Future<void> dispose();
}
