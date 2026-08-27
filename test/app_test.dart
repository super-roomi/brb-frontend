import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:barber_mobile/format.dart';
import 'package:barber_mobile/l10n/app_localizations_en.dart';
import 'package:barber_mobile/l10n/app_localizations_ckb.dart';
import 'package:barber_mobile/l10n/app_localizations_ar.dart';
import 'package:barber_mobile/api/api_client.dart';
import 'package:barber_mobile/l10n_helpers.dart';
import 'package:barber_mobile/state/refresh.dart';
import 'package:barber_mobile/theme.dart';

void main() {
  // The app initializes intl date formatting at runtime (Intl.defaultLocale is
  // set in main.dart); the unit-test harness doesn't, so the intl-backed paths
  // (en/ar) would otherwise throw LocaleDataException.
  setUpAll(() => initializeDateFormatting());

  test('Heritage & Edge palette constants', () {
    expect(Palette.gold, const Color(0xFFC5A059));
    expect(Palette.charcoal, const Color(0xFF1A1A1B));
    expect(Palette.paper, const Color(0xFFFAFAFA));
  });

  test('minute-of-day clock formatting (English)', () {
    final l = AppLocalizationsEn();
    expect(clockTime(l, 'en', 0), '12:00 AM');
    expect(clockTime(l, 'en', 600), '10:00 AM');
    expect(clockTime(l, 'en', 750), '12:30 PM');
    expect(clockTime(l, 'en', 1290), '9:30 PM');
  });

  test('shop wall time applies fixed offset', () {
    final utc = DateTime.utc(2026, 7, 8, 9, 0);
    final wall = shopWallTime(utc, 180); // UTC+3
    expect(wall.hour, 12);
  });

  // Regression: intl has no Kurdish (ckb) date data and silently falls back to
  // Arabic, so booking cards showed Arabic weekday/month names to Kurdish
  // users. These names must now come from the app's own strings.
  group('Kurdish date names come from app strings, not Arabic intl', () {
    final ckb = AppLocalizationsCkb();
    final ar = AppLocalizationsAr();
    // A Wednesday in July (weekday 3, month 7).
    final wednesdayJuly = DateTime.utc(2026, 7, 8, 9, 0);

    test('weekday name is Kurdish, distinct from Arabic', () {
      final kurdish = localizedWeekday(ckb, wednesdayJuly);
      expect(kurdish, ckb.weekday3); // چوارشەممە
      expect(kurdish, isNot(ar.weekday3)); // not الأربعاء
    });

    test('month name is Kurdish, distinct from Arabic', () {
      final kurdish = localizedMonth(ckb, wednesdayJuly);
      expect(kurdish, ckb.month7); // تەمموز
      expect(kurdish, isNot(ar.month7)); // not تموز
    });

    test('full card date line uses Kurdish names and Eastern digits', () {
      final line = localizedShopDateTime(ckb, wednesdayJuly, 180); // UTC+3 → 12:00 PM
      expect(line, contains(ckb.weekday3));
      expect(line, contains(ckb.month7));
      // Day 8 → Eastern digit ٨, never Latin 8.
      expect(line, contains('٨'));
      expect(line, isNot(contains('8')));
    });

    test('short date line uses Kurdish month and Eastern digits', () {
      final line = localizedDateShort(ckb, DateTime(2026, 7, 8));
      expect(line, contains(ckb.month7));
      expect(line, contains('٨')); // day
      expect(line, isNot(contains('2026'))); // year is localized too
    });
  });

  test('new-request signal notifies barber-dashboard listeners', () {
    // The NEW_RESERVATION push calls notifyBarberRequestsChanged(); the barber
    // dashboard listens to this to reload its queue without a manual refresh.
    var fired = 0;
    void listener() => fired++;
    barberRequestsRefresh.addListener(listener);
    addTearDown(() => barberRequestsRefresh.removeListener(listener));

    notifyBarberRequestsChanged();
    expect(fired, 1);
    notifyBarberRequestsChanged();
    expect(fired, 2);
  });

  test('English date names stay on intl (unchanged behaviour)', () {
    final en = AppLocalizationsEn();
    final wed = DateTime(2026, 7, 8, 15, 30);
    expect(localizedWeekday(en, wed), 'Wed');
    expect(localizedMonth(en, wed), 'Jul');
    expect(localizedShopDateTime(en, DateTime.utc(2026, 7, 8, 12, 30), 180),
        'Wed, 8 Jul · 3:30 PM');
    expect(localizedDateShort(en, wed), '8 Jul 2026');
  });

  group("localizedError maps server codes to localized text", () {
    final en = AppLocalizationsEn();
    final ckb = AppLocalizationsCkb();

    test("known code uses the localized string, not the server message", () {
      final e = ApiException(409, errCodeSlotTaken, "That time was just taken. Pick another slot.");
      expect(localizedError(en, e), en.errSlotTaken);
      expect(localizedError(ckb, e), ckb.errSlotTaken);
      expect(localizedError(ckb, e), isNot(equals(e.message)));
    });

    test("transient infra codes collapse to one busy-retry string", () {
      for (final code in ["RATE_LIMITED", "DB_UNAVAILABLE", "UPSTREAM_TIMEOUT", "WRITE_CONFLICT"]) {
        expect(localizedError(en, ApiException(503, code, "x")), en.errBusyRetry);
      }
    });

    test("unknown or dynamic code falls back to the server message", () {
      final e = ApiException(400, "TOO_SOON", "Bookings need at least 30 minutes lead time");
      expect(localizedError(en, e), e.message);
    });
  });
}
