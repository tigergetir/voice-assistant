enum WorkflowActionType {
  launchApp('LAUNCH_APP', 'Uygulama Başlat'),
  openDeepLink('OPEN_DEEP_LINK', 'Deep Link Aç'),
  sendSMS('SEND_SMS', 'SMS Gönder'),
  shareText('SHARE_TEXT', 'Metin Paylaş'),
  dialNumber('DIAL_NUMBER', 'Numara Ara'),
  openBrowser('OPEN_BROWSER', 'Tarayıcı Aç'),
  navigation('NAVIGATION', 'Navigasyon Başlat'),
  createAlarm('CREATE_ALARM', 'Alarm Kur'),
  createCalendarEvent('CREATE_CALENDAR_EVENT', 'Takvim Etkinliği Oluştur'),
  playMedia('PLAY_MEDIA', 'Medya Oynat'),
  pauseMedia('PAUSE_MEDIA', 'Medya Durdur'),
  flashlight('FLASHLIGHT', 'Fener Kontrolü'),
  openSettings('OPEN_SETTINGS', 'Ayarları Aç'),
  delay('DELAY', 'Gecikme / Bekleme'),
  speak('SPEAK', 'Sesli Bildir'),
  notificationRead('NOTIFICATION_READ', 'Bildirim Oku'),
  fileOpen('FILE_OPEN', 'Dosya Aç');

  final String code;
  final String label;

  const WorkflowActionType(this.code, this.label);
}
