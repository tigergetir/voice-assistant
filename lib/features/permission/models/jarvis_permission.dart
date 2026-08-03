enum JarvisPermission {
  microphone('MICROPHONE', 'Mikrofon'),
  camera('CAMERA', 'Kamera'),
  contacts('CONTACTS', 'Kişiler'),
  phone('PHONE', 'Telefon'),
  sms('SMS', 'SMS'),
  notification('NOTIFICATION', 'Bildirimler'),
  location('LOCATION', 'Konum'),
  bluetooth('BLUETOOTH', 'Bluetooth'),
  storage('STORAGE', 'Depolama'),
  calendar('CALENDAR', 'Takvim'),
  alarm('ALARM', 'Alarm'),
  batteryOptimization('BATTERY_OPTIMIZATION', 'Pil Optimizasyonu'),
  foregroundService('FOREGROUND_SERVICE', 'Ön Plan Servisi');

  final String code;
  final String label;

  const JarvisPermission(this.code, this.label);
}
