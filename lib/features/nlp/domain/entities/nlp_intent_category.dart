enum NlpIntentCategory {
  appLaunch('APP_LAUNCH', 'Uygulama Başlatma'),
  phoneCall('PHONE_CALL', 'Telefon Araması'),
  messaging('MESSAGING', 'Mesajlaşma'),
  mediaControl('MEDIA_CONTROL', 'Medya Kontrolü'),
  navigation('NAVIGATION', 'Navigasyon'),
  search('SEARCH', 'Arama'),
  calendar('CALENDAR', 'Takvim'),
  alarm('ALARM', 'Alarm'),
  deviceControl('DEVICE_CONTROL', 'Cihaz Kontrolü'),
  workflow('WORKFLOW', 'Rutin & Workflow'),
  information('INFORMATION', 'Bilgilendirme / Genel'),
  unknown('UNKNOWN', 'Bilinmeyen');

  final String code;
  final String label;

  const NlpIntentCategory(this.code, this.label);
}
