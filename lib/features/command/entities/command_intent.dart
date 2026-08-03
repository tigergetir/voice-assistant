enum CommandIntent {
  openApp('OPEN_APP', 'Uygulama Aç'),
  callContact('CALL_CONTACT', 'Kişiyi Ara'),
  sendSms('SEND_SMS', 'SMS Gönder'),
  readNotification('READ_NOTIFICATION', 'Bildirimleri Oku'),
  setAlarm('SET_ALARM', 'Alarm Kur'),
  manageCalendar('MANAGE_CALENDAR', 'Takvim Yönetimi'),
  controlMedia('CONTROL_MEDIA', 'Medya Kontrolü'),
  manageFiles('MANAGE_FILES', 'Dosya Yönetimi'),
  controlDevice('CONTROL_DEVICE', 'Cihaz Kontrolü'),
  runAutomation('RUN_AUTOMATION', 'Otomasyon Çalıştır'),
  openCamera('OPEN_CAMERA', 'Kamerayı Aç'),
  flashlightOn('FLASHLIGHT_ON', 'Feneri Aç'),
  flashlightOff('FLASHLIGHT_OFF', 'Feneri Kapat'),
  getTime('GET_TIME', 'Saat Kaç'),
  getDate('GET_DATE', 'Tarih Nedir'),
  getWeather('GET_WEATHER', 'Hava Durumu'),
  unknown('UNKNOWN', 'Tanımlanamadı');

  final String code;
  final String label;

  const CommandIntent(this.code, this.label);
}
