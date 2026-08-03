enum AutomationTriggerType {
  manual('Manuel Tetikleme'),
  voiceCommand('Sesli Komut'),
  quickTile('Hızlı Ayar Karosu'),
  widget('Ana Ekran Widgetı'),
  scheduled('Zamanlanmış Görev');

  final String label;
  const AutomationTriggerType(this.label);
}
