enum AlarmRepeatType {
  none('Tek Seferlik'),
  daily('Her Gün'),
  weekdays('Hafta İçi'),
  weekends('Hafta Sonu'),
  custom('Özel Günler');

  final String label;
  const AlarmRepeatType(this.label);
}
