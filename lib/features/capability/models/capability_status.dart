enum CapabilityStatus {
  available('AVAILABLE', 'Kullanılabilir'),
  unavailable('UNAVAILABLE', 'Kullanılamaz'),
  disabled('DISABLED', 'Devre Dışı'),
  permissionRequired('PERMISSION_REQUIRED', 'İzin Bekliyor'),
  error('ERROR', 'Hatalı');

  final String code;
  final String label;

  const CapabilityStatus(this.code, this.label);
}
