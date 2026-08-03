enum BackgroundServiceState {
  stopped('STOPPED', 'Durdu'),
  starting('STARTING', 'Başlatılıyor'),
  running('RUNNING', 'Çalışıyor'),
  paused('PAUSED', 'Duraklatıldı'),
  restarting('RESTARTING', 'Yeniden Başlatılıyor'),
  error('ERROR', 'Hata');

  final String code;
  final String label;

  const BackgroundServiceState(this.code, this.label);
}
