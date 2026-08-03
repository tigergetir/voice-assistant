enum ContactSearchStatus {
  exactMatch('Tam Eşleşme'),
  fuzzyMatch('Yakın Eşleşme'),
  aliasMatch('Takma Ad Eşleşmesi'),
  multipleFound('Birden Fazla Sonuç'),
  notFound('Kişi Bulunamadı');

  final String label;
  const ContactSearchStatus(this.label);
}
