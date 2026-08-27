import 'package:intl/intl.dart';

final _priceFormat = NumberFormat.decimalPattern();

String formatPrice(int amount) => '${_priceFormat.format(amount)} IQD';

/// Wall-clock time at the shop for a UTC instant (shops carry a fixed offset).
DateTime shopWallTime(DateTime utc, int utcOffsetMinutes) =>
    utc.toUtc().add(Duration(minutes: utcOffsetMinutes));

// Date formatting that involves weekday or month NAMES lives in l10n_helpers.dart
// (localizedShopDateTime / localizedDateShort), not here: `intl` has no Kurdish
// data and would render those names in Arabic. Anything in this file must stay
// language-neutral (numbers, offsets) so it can't reintroduce that bug.
