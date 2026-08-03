enum AutomationActionType {
  appOpen('Uygulama Aç'),
  call('Kişiyi Ara'),
  sendSMS('SMS Gönder'),
  flashlight('El Feneri Kontrolü'),
  mediaVolume('Ses Seviyesi Ayarla'),
  openBrowser('Web Tarayıcı Aç'),
  alarmCreate('Alarm Kur'),
  calendarCreate('Takvim Etkinliği Ekle'),
  notificationRead('Bildirimleri Oku'),
  fileOpen('Dosya Aç'),
  delay('Gecikme Bekle'),
  speak('Sesli Mesaj Oku');

  final String label;
  const AutomationActionType(this.label);
}
