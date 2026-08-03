enum EngineLifecycleState {
  created('CREATED', 'Oluşturuldu'),
  initializing('INITIALIZING', 'Başlatılıyor'),
  ready('READY', 'Hazır'),
  running('RUNNING', 'Çalışıyor'),
  paused('PAUSED', 'Duraklatıldı'),
  stopped('STOPPED', 'Durduruldu'),
  disposed('DISPOSED', 'Kapatıldı'),
  error('ERROR', 'Hata');

  final String code;
  final String label;

  const EngineLifecycleState(this.code, this.label);
}
