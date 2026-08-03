enum IntentType {
  launchApplication('LAUNCH_APP', 'Uygulama Aç'),
  dial('DIAL', 'Telefon Arama'),
  sms('SMS', 'SMS Gönder'),
  email('EMAIL', 'E-Posta Oluştur'),
  navigation('NAVIGATION', 'Harita Rotası / Navigasyon'),
  openUrl('OPEN_URL', 'Web Bağlantısı Aç'),
  openFolder('OPEN_FOLDER', 'Klasör Aç'),
  camera('CAMERA', 'Kamera Aç'),
  gallery('GALLERY', 'Galeri Aç'),
  settings('SETTINGS', 'Sistem Ayarları'),
  bluetooth('BLUETOOTH', 'Bluetooth Ayarları'),
  wifiSettings('WIFI_SETTINGS', 'Wi-Fi Ayarları'),
  share('SHARE', 'Paylaş'),
  voiceSearch('VOICE_SEARCH', 'Sesli Arama'),
  calendar('CALENDAR', 'Takvim Görevi'),
  alarm('ALARM', 'Alarm Kur'),
  media('MEDIA', 'Medya Oynat'),
  filePicker('FILE_PICKER', 'Dosya Seçici'),
  documentViewer('DOCUMENT_VIEWER', 'Belge Görüntüleyici');

  final String code;
  final String label;

  const IntentType(this.code, this.label);
}
