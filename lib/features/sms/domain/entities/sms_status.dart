enum SMSStatus {
  success('SMS Gönderildi'),
  failed('SMS Gönderimi Başarısız'),
  cancelled('İptal Edildi'),
  permissionDenied('SMS İzni Yok'),
  emptyMessage('Mesaj İçeriği Boş'),
  contactNotFound('Kişi Bulunamadı'),
  multipleContactsFound('Birden Fazla Kişi Bulundu'),
  invalidNumber('Geçersiz Telefon Numarası'),
  noSmsApp('SMS Uygulaması Bulunamadı');

  final String label;
  const SMSStatus(this.label);
}
