enum AudioStreamType {
  media('Medya Sesi'),
  ring('Zil Sesi'),
  notification('Bildirim Sesi'),
  alarm('Alarm Sesi');

  final String label;
  const AudioStreamType(this.label);
}
