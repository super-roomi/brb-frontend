import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:barber_mobile/format.dart';
import 'package:barber_mobile/l10n/app_localizations_en.dart';
import 'package:barber_mobile/l10n_helpers.dart';
import 'package:barber_mobile/theme.dart';

void main() {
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
}
