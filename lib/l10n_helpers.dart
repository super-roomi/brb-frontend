import 'package:intl/intl.dart';

import 'api/api_client.dart' show ApiException, errCodeSlotTaken;
import 'format.dart' show shopWallTime;
import 'l10n/app_localizations.dart';

/// The user-facing text for a server error, localized by its stable `code`.
///
/// The backend owns the codes; the app owns their translated text (backend
/// messages are English-only). An unknown code — a dynamic message like the
/// booking lead-time limits, or a new code the app hasn't localized yet — falls
/// back to the server's own message so the user still sees something specific.
String localizedError(AppLocalizations l, ApiException e) => switch (e.code) {
      errCodeSlotTaken => l.errSlotTaken,
      'OUTSIDE_HOURS' => l.errOutsideHours,
      'BOOKING_NOT_LIVE' => l.errBookingNotLive,
      'ALREADY_CANCELLED' => l.errAlreadyCancelled,
      'ALREADY_DECIDED' => l.errAlreadyDecided,
      'NAME_REJECTED' => l.errNameRejected,
      'NAME_ALREADY_SET' => l.errNameAlreadySet,
      'ALREADY_IN_REFERRAL' => l.errAlreadyInReferral,
      'NO_REFERRAL' => l.errNoReferral,
      'REFERRAL_CODE_INVALID' => l.errReferralCodeInvalid,
      'REFERRAL_SELF' => l.errReferralSelf,
      'NOT_A_BARBER' => l.errNotABarber,
      'BAD_CREDENTIALS' => l.errBadCredentials,
      'REFRESH_INVALID' => l.errSessionExpired,
      // Transient infrastructure: the backend already sorts these from bugs.
      'RATE_LIMITED' ||
      'DB_UNAVAILABLE' ||
      'UPSTREAM_TIMEOUT' ||
      'WRITE_CONFLICT' =>
        l.errBusyRetry,
      // Server bug or a field-validation string: generic, don't leak internals.
      'INTERNAL' || 'VALIDATION' => l.errGeneric,
      _ => e.message,
    };

/// Localized weekday name (0 = Sunday … 6 = Saturday).
String weekdayName(AppLocalizations l, int weekday) => switch (weekday) {
      0 => l.weekday0,
      1 => l.weekday1,
      2 => l.weekday2,
      3 => l.weekday3,
      4 => l.weekday4,
      5 => l.weekday5,
      _ => l.weekday6,
    };

/// Localized month name (1 = January … 12 = December).
String monthName(AppLocalizations l, int month) => switch (month) {
      1 => l.month1,
      2 => l.month2,
      3 => l.month3,
      4 => l.month4,
      5 => l.month5,
      6 => l.month6,
      7 => l.month7,
      8 => l.month8,
      9 => l.month9,
      10 => l.month10,
      11 => l.month11,
      _ => l.month12,
    };

/// True for Kurdish Sorani, which `intl` has no date data for. See below.
bool _isCkb(AppLocalizations l) => l.localeName.startsWith('ckb');

/// Weekday name for a date, correct in every supported language.
///
/// `intl`'s DateFormat has no `ckb` data and silently falls back to Arabic
/// (see [intlLocale]), so a Kurdish user was shown Arabic weekday names on
/// booking cards. Kurdish therefore comes from the app's own strings; English
/// and Arabic keep intl's abbreviated names unchanged.
String localizedWeekday(AppLocalizations l, DateTime d) => _isCkb(l)
    ? weekdayName(l, d.weekday % 7) // DateTime: Mon=1..Sun=7 → 0=Sun..6=Sat
    : DateFormat('EEE', intlLocale(l.localeName)).format(d);

/// Month name for a date — Kurdish from app strings, en/ar from intl. Same
/// reason as [localizedWeekday]: ckq fell back to Arabic month names.
String localizedMonth(AppLocalizations l, DateTime d) => _isCkb(l)
    ? monthName(l, d.month)
    : DateFormat('MMM', intlLocale(l.localeName)).format(d);

/// "Wed, 5 Jul · 3:30 PM" — the booking-card date line, localized.
///
/// English and Arabic go through intl exactly as before; only Kurdish is
/// rebuilt from app strings (with localized digits and the app's own AM/PM),
/// because intl would otherwise render its weekday and month names in Arabic.
String localizedShopDateTime(
  AppLocalizations l,
  DateTime utc,
  int utcOffsetMinutes,
) {
  final wall = shopWallTime(utc, utcOffsetMinutes);
  if (_isCkb(l)) {
    final weekday = weekdayName(l, wall.weekday % 7);
    final day = localizeDigits('${wall.day}', l.localeName);
    final month = monthName(l, wall.month);
    final time = clockTime(l, l.localeName, wall.hour * 60 + wall.minute);
    return '$weekday، $day $month · $time';
  }
  return DateFormat('EEE, d MMM · h:mm a', intlLocale(l.localeName)).format(wall);
}

/// "5 Jul 2026" — a plain calendar date, localized. Same ckb handling as above.
String localizedDateShort(AppLocalizations l, DateTime d) {
  if (_isCkb(l)) {
    final day = localizeDigits('${d.day}', l.localeName);
    final year = localizeDigits('${d.year}', l.localeName);
    return '$day ${monthName(l, d.month)} $year';
  }
  return DateFormat('d MMM yyyy', intlLocale(l.localeName)).format(d);
}

/// Localized reservation status label.
String statusLabel(AppLocalizations l, String status) => switch (status) {
      "CONFIRMED" => l.statusConfirmed,
      "COMPLETED" => l.statusCompleted,
      _ => l.statusCancelled,
    };

/// The `intl` package (DateFormat/NumberFormat) has no data for Kurdish
/// Sorani (`ckb`), so formatting with it throws `invalid locale "ckb"`.
/// Arabic is the closest supported script — use it for ckb's number/date
/// formatting while the app's own strings stay Kurdish.
String intlLocale(String localeName) =>
    localeName.startsWith('ckb') ? 'ar' : localeName;

/// Arabic/Kurdish locales in Iraq use Eastern Arabic-Indic digits (٠١٢…).
/// `intl` renders Latin digits even for the `ar` locale, so we map explicitly.
bool usesArabicDigits(String localeName) =>
    localeName.startsWith('ar') || localeName.startsWith('ckb');

const _easternDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

/// Convert Latin digits 0-9 in [s] to Eastern Arabic-Indic digits.
String toArabicDigits(String s) =>
    s.replaceAllMapped(RegExp(r'[0-9]'), (m) => _easternDigits[int.parse(m[0]!)]);

/// Apply Eastern digits only for Arabic/Kurdish locales; otherwise unchanged.
String localizeDigits(String s, String localeName) =>
    usesArabicDigits(localeName) ? toArabicDigits(s) : s;

/// Grouped amount + localized currency, e.g. "15,000 IQD" / "١٥٬٠٠٠ د.ع".
String money(AppLocalizations l, String localeName, int amount) {
  final grouped = NumberFormat.decimalPattern(intlLocale(localeName)).format(amount);
  return l.currencyIqd(localizeDigits(grouped, localeName));
}

/// Just the 12-hour "h:mm" part, with localized digits — no period word.
/// Split out so callers that stack the time over its AM/PM (the date panels on
/// booking cards) don't have to re-derive the arithmetic.
String clockHourMinute(String localeName, int minute) {
  final h = minute ~/ 60;
  final m = minute % 60;
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return localizeDigits('$h12:${m.toString().padLeft(2, '0')}', localeName);
}

/// The localized period word (AM/PM) for a minute-of-day.
String clockPeriod(AppLocalizations l, int minute) =>
    minute ~/ 60 >= 12 ? l.timePm : l.timeAm;

/// 12-hour clock time with a localized period word. English: "10:00 AM".
/// Arabic/Kurdish: Eastern digits + translated morning/afternoon, e.g.
/// "١٠:٠٠ صباحًا".
String clockTime(AppLocalizations l, String localeName, int minute) =>
    '${clockHourMinute(localeName, minute)} ${clockPeriod(l, minute)}';
