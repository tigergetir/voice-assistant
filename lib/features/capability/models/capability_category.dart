enum CapabilityCategory {
  system('SYSTEM', 'Sistem'),
  phone('PHONE', 'Telefon'),
  communication('COMMUNICATION', 'İletişim'),
  media('MEDIA', 'Medya & Ses'),
  files('FILES', 'Dosya Yönetimi'),
  network('NETWORK', 'Ağ & Web'),
  device('DEVICE', 'Cihaz Donanımı'),
  ai('AI', 'Yapay Zeka'),
  utility('UTILITY', 'Araçlar'),
  automation('AUTOMATION', 'Otomasyon');

  final String code;
  final String label;

  const CapabilityCategory(this.code, this.label);
}
