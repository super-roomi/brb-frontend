import 'package:intl/intl.dart';

import 'l10n/app_localizations.dart';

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

/// 12-hour clock time with a localized period word. English: "10:00 AM".
/// Arabic/Kurdish: Eastern digits + translated morning/afternoon, e.g.
/// "١٠:٠٠ صباحًا".
String clockTime(AppLocalizations l, String localeName, int minute) {
  final h = minute ~/ 60;
  final m = minute % 60;
  final period = h >= 12 ? l.timePm : l.timeAm;
  final h12 = h % 12 == 0 ? 12 : h % 12;
  final t = '$h12:${m.toString().padLeft(2, '0')}';
  return '${localizeDigits(t, localeName)} $period';
}
