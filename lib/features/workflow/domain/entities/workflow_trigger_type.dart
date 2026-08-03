enum WorkflowTriggerType {
  voiceCommand('VOICE_COMMAND', 'Sesli Komut'),
  manual('MANUAL', 'Manuel Tetikleme'),
  quickSettingsTile('QUICK_SETTINGS_TILE', 'Hızlı Ayarlar Karosu'),
  widget('WIDGET', 'Masaüstü Widget'),
  scheduled('SCHEDULED', 'Zamanlanmış'),
  appOpened('APP_OPENED', 'Uygulama Açıldığında'),
  headsetConnected('HEADSET_CONNECTED', 'Kulaklık Bağlandığında'),
  bluetoothConnected('BLUETOOTH_CONNECTED', 'Bluetooth Bağlandığında'),
  chargingStarted('CHARGING_STARTED', 'Şarja Takıldığında');

  final String code;
  final String label;

  const WorkflowTriggerType(this.code, this.label);
}
