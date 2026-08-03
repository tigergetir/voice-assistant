enum AppIntegrationAction {
  launchApp('LAUNCH_APP', 'Uygulama Aç'),
  openDeepLink('OPEN_DEEP_LINK', 'Deep Link Aç'),
  search('SEARCH', 'Arama Yap'),
  shareText('SHARE_TEXT', 'Metin Paylaş'),
  shareImage('SHARE_IMAGE', 'Resim Paylaş'),
  openProfile('OPEN_PROFILE', 'Profil Aç'),
  openChat('OPEN_CHAT', 'Sohbet Aç'),
  openLocation('OPEN_LOCATION', 'Konum/Navigasyon Aç'),
  playMedia('PLAY_MEDIA', 'Medya Çal/Oynat'),
  composeEmail('COMPOSE_EMAIL', 'E-posta Yaz'),
  composeSMS('COMPOSE_SMS', 'SMS Yaz'),
  dialNumber('DIAL_NUMBER', 'Numara Çevir'),
  openFolder('OPEN_FOLDER', 'Klasör Aç'),
  openSettings('OPEN_SETTINGS', 'Ayarlar Aç');

  final String code;
  final String label;

  const AppIntegrationAction(this.code, this.label);
}
