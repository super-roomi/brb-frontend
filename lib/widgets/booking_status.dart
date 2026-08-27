import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../l10n_helpers.dart';
import '../theme.dart';

/// Per-status colour set shared by a card's date panel and its status pill, so
/// the two always read as the same colour. Text tones are picked dark enough to
/// stay legible on their light tinted backgrounds.
///
/// Shared between the customer's bookings list and the barber's day view so a
/// given status looks identical on both sides of the app.
class StatusColors {
  final Color panelBg;
  final Color panelFg;
  final Color pillBg;
  final Color pillFg;

  const StatusColors({
    required this.panelBg,
    required this.panelFg,
    required this.pillBg,
    required this.pillFg,
  });
}

StatusColors statusColors(String status) {
  switch (status) {
    case 'CONFIRMED': // green
      return const StatusColors(
        panelBg: Color(0xFFE3F3EA),
        panelFg: Color(0xFF1B6B40),
        pillBg: Color(0xFFD9EFE2),
        pillFg: Color(0xFF1F6F43),
      );
    case 'PENDING': // yellow
      return const StatusColors(
        panelBg: Color(0xFFFBF1C7),
        panelFg: Color(0xFF87680A),
        pillBg: Color(0xFFFBF1C7),
        pillFg: Color(0xFF87680A),
      );
    case 'COMPLETED': // gold
      return const StatusColors(
        panelBg: Palette.goldSoft,
        panelFg: Palette.goldDark,
        pillBg: Palette.goldSoft,
        pillFg: Palette.goldDark,
      );
    case 'CANCELLED': // red
    case 'DECLINED': // red
      return const StatusColors(
        panelBg: Color(0xFFF7E3E3),
        panelFg: Color(0xFF9B1C1C),
        pillBg: Color(0xFFF6DEDE),
        pillFg: Color(0xFF9B1C1C),
      );
    default:
      return const StatusColors(
        panelBg: Palette.border,
        panelFg: Palette.inkFaint,
        pillBg: Palette.border,
        pillFg: Palette.inkFaint,
      );
  }
}

class StatusPill extends StatelessWidget {
  final String status;
  final StatusColors colors;

  const StatusPill({super.key, required this.status, required this.colors});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final label = switch (status) {
      'PENDING' => l.statusPending,
      'DECLINED' => l.statusDeclined,
      _ => statusLabel(l, status),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.pillBg,
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      child: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: colors.pillFg, letterSpacing: 0.8),
      ),
    );
  }
}
