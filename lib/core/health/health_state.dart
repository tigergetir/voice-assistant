enum HealthState {
  healthy('HEALTHY', 'Sağlıklı'),
  warning('WARNING', 'Uyarı'),
  critical('CRITICAL', 'Kritik'),
  offline('OFFLINE', 'Çevrim Dışı'),
  unknown('UNKNOWN', 'Bilinmiyor');

  final String code;
  final String label;

  const HealthState(this.code, this.label);
}
