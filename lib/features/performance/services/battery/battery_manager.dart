class BatteryManager {
  int _batteryLevel = 85;
  bool _isCharging = false;
  bool _isPowerSaveMode = false;

  int get batteryLevel => _batteryLevel;
  bool get isCharging => _isCharging;
  bool get isPowerSaveMode => _isPowerSaveMode;

  bool get isLowBattery => _batteryLevel <= 20 && !_isCharging;

  void updateBatteryStatus({
    required int level,
    required bool isCharging,
    bool isPowerSaveMode = false,
  }) {
    _batteryLevel = level.clamp(0, 100);
    _isCharging = isCharging;
    _isPowerSaveMode = isPowerSaveMode;
  }

  bool shouldThrottleNonEssentialTasks() {
    return isLowBattery || _isPowerSaveMode;
  }

  List<String> getOptimizationSuggestions() {
    final suggestions = <String>[];
    if (isLowBattery) {
      suggestions.add('Pil seviyesi %20 altında. Arka plan animasyonları ve kontrol taramaları azaltıldı.');
    }
    if (_isPowerSaveMode) {
      suggestions.add('Android Güç Tasarrufu Modu etkin. Arka plan ses seviyesi denetimleri ertelendi.');
    }
    if (_batteryLevel > 20 && !_isPowerSaveMode) {
      suggestions.add('Pil durumu ideal. Tüm motorlar optimum hızda çalışıyor.');
    }
    return suggestions;
  }
}
