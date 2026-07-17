import 'package:intl/intl.dart';

final _priceFormat = NumberFormat.decimalPattern();

String formatPrice(int amount) => '${_priceFormat.format(amount)} IQD';

/// Wall-clock time at the shop for a UTC instant (shops carry a fixed offset).
DateTime shopWallTime(DateTime utc, int utcOffsetMinutes) =>
    utc.toUtc().add(Duration(minutes: utcOffsetMinutes));

String formatShopTime(DateTime utc, int utcOffsetMinutes) {
  final wall = shopWallTime(utc, utcOffsetMinutes);
  return DateFormat('EEE, d MMM · h:mm a').format(wall);
}

String formatDateShort(DateTime d) => DateFormat('d MMM yyyy').format(d);

const weekdayNames = [
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];
