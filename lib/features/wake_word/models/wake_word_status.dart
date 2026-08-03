enum WakeWordStatus {
  stopped('STOPPED', 'Durdu'),
  initializing('INITIALIZING', 'Başlatılıyor'),
  listening('LISTENING', 'Dinliyor'),
  cooldown('COOLDOWN', 'Soğuma Süresi'),
  paused('PAUSED', 'Duraklatıldı'),
  error('ERROR', 'Hata');

  final String code;
  final String label;

  const WakeWordStatus(this.code, this.label);
}
