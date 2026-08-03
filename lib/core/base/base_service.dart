abstract class BaseService {
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    if (_isInitialized) return;
    await onInit();
    _isInitialized = true;
  }

  Future<void> onInit();

  Future<void> dispose() async {
    if (!_isInitialized) return;
    await onDispose();
    _isInitialized = false;
  }

  Future<void> onDispose() async {}
}
