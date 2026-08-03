enum CallStatus {
  success('Arama Başlatıldı'),
  failed('Arama Başarısız'),
  cancelled('İptal Edildi'),
  permissionDenied('Telefon İzni Yok'),
  contactNotFound('Kişi Bulunamadı'),
  multipleContactsFound('Birden Fazla Kişi Bulundu'),
  invalidNumber('Geçersiz Numara'),
  noPhoneApp('Arama Uygulaması Bulunamadı');

  final String label;
  const CallStatus(this.label);
}
