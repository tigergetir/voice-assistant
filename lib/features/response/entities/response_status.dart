enum ResponseStatus {
  success('SUCCESS', 'Başarılı'),
  warning('WARNING', 'Uyarı'),
  error('ERROR', 'Hata'),
  info('INFO', 'Bilgi'),
  unknown('UNKNOWN', 'Anlaşılamadı');

  final String code;
  final String label;

  const ResponseStatus(this.code, this.label);
}
