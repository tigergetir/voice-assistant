import 'package:intl/intl.dart';

extension DateTimeExtensions on DateTime {
  String toFormattedTime() {
    return DateFormat('HH:mm').format(this);
  }

  String toFormattedDate() {
    return DateFormat('dd.MM.yyyy').format(this);
  }

  String toFormattedDateTime() {
    return DateFormat('dd.MM.yyyy HH:mm').format(this);
  }

  bool isToday() {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }
}
