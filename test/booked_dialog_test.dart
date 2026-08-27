import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:barber_mobile/api/models.dart';
import 'package:barber_mobile/l10n/app_localizations.dart';
import 'package:barber_mobile/l10n/app_localizations_en.dart';
import 'package:barber_mobile/widgets/booked_dialog.dart';

Reservation _reservation(String status) => Reservation(
      id: 'r1',
      status: status,
      startsAt: DateTime(2026, 7, 8, 18, 30),
      endsAt: DateTime(2026, 7, 8, 19, 0),
      shop: const ReservationShop(
        id: 's1',
        name: 'Test Shop',
        address: 'Somewhere',
        imageUrl: null,
        utcOffsetMinutes: 180,
        referralDiscount: 0,
      ),
      service: const Service(id: 'sv1', name: 'Cut', durationMin: 30, price: 10000),
      barber: null,
      payableAmount: 10000,
    );

Widget _wrap(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

void main() {
  setUpAll(() => initializeDateFormatting('en'));

  final awaitingApproval = AppLocalizationsEn().awaitingApproval;

  testWidgets('a PENDING booking shows the awaiting-approval badge', (tester) async {
    await tester.pumpWidget(_wrap(BookedDialog(reservation: _reservation('PENDING'))));
    expect(find.text(awaitingApproval), findsOneWidget);
  });

  testWidgets('an auto-approved (CONFIRMED) booking hides the badge', (tester) async {
    await tester.pumpWidget(_wrap(BookedDialog(reservation: _reservation('CONFIRMED'))));
    // This is the bug the shared dialog fixed: the full booking flow used to
    // show "awaiting approval" even for an already-confirmed booking.
    expect(find.text(awaitingApproval), findsNothing);
  });
}
