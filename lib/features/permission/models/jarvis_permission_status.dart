enum JarvisPermissionStatus {
  unknown('UNKNOWN', 'Bilinmiyor'),
  granted('GRANTED', 'Verildi'),
  denied('DENIED', 'Reddedildi'),
  permanentlyDenied('PERMANENTLY_DENIED', 'Kalıcı Reddedildi'),
  restricted('RESTRICTED', 'Kısıtlandı'),
  limited('LIMITED', 'Sınırlı');

  final String code;
  final String label;

  const JarvisPermissionStatus(this.code, this.label);
}
