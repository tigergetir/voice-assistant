enum FileCategory {
  downloads('İndirilenler'),
  pdf('PDF Dokümanları'),
  images('Resimler'),
  videos('Videolar'),
  audio('Müzik/Ses Dosyaları'),
  all('Tüm Dosyalar');

  final String label;
  const FileCategory(this.label);
}
