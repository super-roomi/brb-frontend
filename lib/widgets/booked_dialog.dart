import 'package:flutter/material.dart';

import '../api/models.dart';
import '../l10n/app_localizations.dart';
import '../l10n_helpers.dart';
import '../theme.dart';

/// Booking-confirmed dialog, shared by the full booking flow, the express
/// (quick-book) flow, and book-for-two. Shows the service, shop, barber and
/// localized time, plus an "awaiting approval" badge — but only when the
/// reservation is still PENDING. An auto-approved booking comes back CONFIRMED,
/// and for those the badge is hidden (it previously showed unconditionally in
/// the full flow, wrongly telling the user an already-confirmed booking was
/// awaiting approval).
class BookedDialog extends StatelessWidget {
  const BookedDialog({super.key, required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final pending = reservation.status == 'PENDING';
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 28,
              backgroundColor: Palette.gold,
              child: Icon(Icons.check, size: 32, color: Palette.charcoal),
            ),
            const SizedBox(height: 16),
            Text(l.booked, style: text.headlineSmall),
            const SizedBox(height: 8),
            Text(
              '${reservation.service.name}\n${reservation.shop.name}\n'
              '${reservation.barber != null ? '${l.withBarber(reservation.barber!.name)}\n' : ''}'
              '${localizedShopDateTime(l, reservation.startsAt, reservation.shop.utcOffsetMinutes)}',
              textAlign: TextAlign.center,
              style: text.bodyMedium,
            ),
            if (pending) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Palette.goldSoft.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  l.awaitingApproval,
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(color: Palette.goldDark),
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l.actionDone),
            ),
          ],
        ),
      ),
    );
  }
}
