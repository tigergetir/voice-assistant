import 'dart:collection';

class MemoryManager {
  final int maxCacheItems;
  final LinkedHashMap<String, dynamic> _lruCache = LinkedHashMap<String, dynamic>();

  MemoryManager({this.maxCacheItems = 50});

  int get currentCacheSize => _lruCache.length;

  void putCache(String key, dynamic value) {
    if (_lruCache.containsKey(key)) {
      _lruCache.remove(key);
    } else if (_lruCache.length >= maxCacheItems) {
      _lruCache.remove(_lruCache.keys.first);
    }
    _lruCache[key] = value;
  }

  dynamic getCache(String key) {
    if (!_lruCache.containsKey(key)) return null;
    final value = _lruCache.remove(key);
    _lruCache[key] = value;
    return value;
  }

  void trimCache() {
    _lruCache.clear();
  }

  bool isHighMemoryUsage(double ramUsageMb, {double maxThresholdMb = 250.0}) {
    return ramUsageMb >= maxThresholdMb;
  }
}
