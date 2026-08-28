import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/api_client.dart';
import '../api/models.dart';
import '../api/repository.dart';
import '../format.dart';
import '../l10n/app_localizations.dart';
import '../l10n_helpers.dart';
import '../state/auth_controller.dart';
import '../state/refresh.dart';
import '../theme.dart';
import '../widgets/async_view.dart';
import '../widgets/booking_status.dart';
import '../widgets/sign_in_gate.dart';
import 'notifications_screen.dart';
import 'quick_book_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  late Future<List<Reservation>> _upcoming = Repository.instance.myReservations('upcoming');
  int _unread = 0;

  @override
  void initState() {
    super.initState();
    bookingsRefresh.addListener(_reload);
    _loadUnread();
  }

  @override
  void dispose() {
    bookingsRefresh.removeListener(_reload);
    super.dispose();
  }

  bool get _isGuest => context.read<AuthController>().isGuest;

  Future<void> _loadUnread() async {
    if (_isGuest) return;
    try {
      final n = await Repository.instance.notifications();
      if (mounted) setState(() => _unread = n.unread);
    } catch (_) {}
  }

  void _reload() {
    // Every refresh trigger funnels through here — the bookingsRefresh
    // listener, the Bookings tab tap, returning from notifications — so this is
    // the single place that has to stop a guest firing an authenticated request
    // it would only get a 401 for.
    if (!mounted || _isGuest) return;
    // Only the upcoming list lives here now; history is fetched by its own
    // screen when opened, so reopening this tab is one request, not two.
    setState(() => _upcoming = Repository.instance.myReservations('upcoming'));
    _loadUnread();
  }

  Future<void> _cancel(Reservation reservation) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Text(l.cancelBooking),
        content: Text(
          l.cancelBookingBody(
            reservation.service.name,
            reservation.shop.name,
            localizedShopDateTime(l, reservation.startsAt, reservation.shop.utcOffsetMinutes),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.keepIt),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.cancelBookingConfirm, style: const TextStyle(color: Palette.error)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await Repository.instance.cancelReservation(reservation.id);
      _reload();
    } on ApiException catch (e) {
      if (!mounted) return;
      context.showErrorSnackBar(localizedError(AppLocalizations.of(context), e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // Watched, not read: signing in from the prompt rebuilds straight into the
    // real list. Returning before `_upcoming` is touched also means the (late)
    // future is never created for a guest, so no request is fired at all.
    final isGuest = context.watch<AuthController>().isGuest;
    if (isGuest) {
      return Scaffold(
        appBar: AppBar(title: Text(l.myBookings)),
        body: SignInPrompt(message: l.signInForBookings),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(l.myBookings),
        actions: [
          // History is a quiet second-tier action: most people are here for
          // what's next, not what's past, so it sits in the bar instead of
          // taking half the screen as a tab.
          IconButton(
            tooltip: l.history,
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const BookingHistoryScreen()),
            ),
          ),
          IconButton(
            tooltip: l.notifications,
            icon: Badge(
              isLabelVisible: _unread > 0,
              label: Text('$_unread'),
              child: const Icon(Icons.notifications_none),
            ),
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
              // A decision may have changed a booking's status; refresh.
              _reload();
            },
          ),
        ],
      ),
      body: _BookingList(
        future: _upcoming,
        emptyMessage: l.noUpcoming,
        onReload: _reload,
        onCancel: _cancel,
        // Nothing booked yet: offer the express flow rather than leaving the
        // user to find their own way back to Home. Booking from there fires
        // notifyBookingsChanged(), which this screen already listens for, so
        // the new booking lands in this list on return.
        emptyAction: FilledButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const QuickBookScreen()),
          ),
          // The theme sizes primary buttons full-width (Size.fromHeight), which
          // is right for a screen's main action but heavy for an empty-state
          // nudge. Shrink-wrap this one, keeping 48dp of height for the tap
          // target; the theme is left alone so every other button is unchanged.
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 24),
          ),
          icon: const Icon(Icons.bolt, size: 20),
          label: Text(l.quickBook),
        ),
      ),
    );
  }
}

/// Past bookings, opened from the Bookings tab's history action. Read-only —
/// a completed or cancelled booking has nothing left to cancel — and it fetches
/// its own list on open so the main tab doesn't pay for data it isn't showing.
class BookingHistoryScreen extends StatefulWidget {
  const BookingHistoryScreen({super.key});

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  late Future<List<Reservation>> _past = Repository.instance.myReservations('past');

  void _reload() {
    if (!mounted) return;
    setState(() => _past = Repository.instance.myReservations('past'));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.history)),
      body: _BookingList(
        future: _past,
        emptyMessage: l.noHistory,
        onReload: _reload,
        onCancel: null,
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  final Future<List<Reservation>> future;
  final String emptyMessage;
  final VoidCallback onReload;
  final Future<void> Function(Reservation)? onCancel;

  /// Shown under the empty message — the upcoming list offers a way to book;
  /// history has nothing to act on, so it passes null.
  final Widget? emptyAction;

  const _BookingList({
    required this.future,
    required this.emptyMessage,
    required this.onReload,
    required this.onCancel,
    this.emptyAction,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => onReload(),
      child: FutureBuilder<List<Reservation>>(
        future: future,
        builder: (context, snapshot) => AsyncView<List<Reservation>>(
          snapshot: snapshot,
          onRetry: onReload,
          isEmpty: (r) => r.isEmpty,
          emptyMessage: emptyMessage,
          emptyAction: emptyAction,
          builder: (reservations) {
            // A "book for two" double is two reservations sharing a groupId.
            // Collapse them into a single card so the customer sees one deal
            // booking, not two near-identical rows.
            final groups = _groupBookings(reservations);
            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              itemCount: groups.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final group = groups[i];
                return group.length == 2
                    ? _DoubleTile(cuts: group, onCancel: onCancel)
                    : _BookingTile(reservation: group.first, onCancel: onCancel);
              },
            );
          },
        ),
      ),
    );
  }
}

/// Collapses reservations into display groups: the two cuts of a "book for two"
/// double (same groupId) become one group; every other booking is its own.
/// Order is preserved by first appearance.
List<List<Reservation>> _groupBookings(List<Reservation> items) {
  final groups = <List<Reservation>>[];
  final indexByGroup = <String, int>{};
  for (final r in items) {
    final g = r.groupId;
    if (g == null) {
      groups.add([r]);
      continue;
    }
    final at = indexByGroup[g];
    if (at == null) {
      indexByGroup[g] = groups.length;
      groups.add([r]);
    } else {
      groups[at].add(r);
    }
  }
  return groups;
}

/// One card for a "book for two" double: both cuts, the deal label, and the
/// combined price. Cancelling cancels the whole group (the backend does that
/// when either cut is cancelled).
class _DoubleTile extends StatelessWidget {
  final List<Reservation> cuts;
  final Future<void> Function(Reservation)? onCancel;

  const _DoubleTile({required this.cuts, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    // The initiator's own cut has no guest name; the friend's carries one.
    final yours = cuts.firstWhere((c) => c.guestName == null, orElse: () => cuts.first);
    final friend = cuts.firstWhere((c) => c.guestName != null, orElse: () => cuts.last);
    // The card leads with whichever cut is earlier in the day.
    final lead = cuts.reduce((a, b) => a.startsAt.isBefore(b.startsAt) ? a : b);
    final c = statusColors(lead.status);
    final cancellable = onCancel != null &&
        (lead.status == 'CONFIRMED' || lead.status == 'PENDING');
    final original = cuts.fold<int>(0, (sum, r) => sum + r.service.price);
    final payable = cuts.fold<int>(0, (sum, r) => sum + r.payableAmount);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DatePanel(reservation: lead, colors: c),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StatusPill(status: lead.status, colors: c),
                        const SizedBox(width: 8),
                        const Spacer(),
                        Text(
                          money(l, l.localeName, original),
                          style: text.bodySmall?.copyWith(
                            color: Palette.inkFaint,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          money(l, l.localeName, payable),
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Palette.goldDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // The temporary-deal label, so it's unmistakable this booking
                    // came from a promotion.
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Palette.goldSoft,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.group, size: 13, color: Palette.goldDark),
                          const SizedBox(width: 5),
                          Text(
                            l.doubleDealLabel,
                            style: text.labelSmall?.copyWith(
                              color: Palette.goldDark,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(lead.shop.name, style: text.titleLarge),
                    if (lead.barber != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        l.withBarber(lead.barber!.name),
                        style: text.bodyMedium?.copyWith(color: Palette.inkSoft),
                      ),
                    ],
                    const SizedBox(height: 8),
                    // The two cuts, labelled so the barber-facing guest name and
                    // the customer's own cut are both clear.
                    _DoubleCutLine(who: l.yourCutLabel, service: yours.service.name),
                    const SizedBox(height: 2),
                    _DoubleCutLine(
                      who: friend.guestName ?? l.friendsCut,
                      service: friend.service.name,
                    ),
                    if (cancellable) ...[
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton.icon(
                          onPressed: () => onCancel!(lead),
                          icon: const Icon(Icons.close_rounded, size: 18),
                          label: Text(l.cancelBookingConfirm),
                          style: TextButton.styleFrom(foregroundColor: Palette.error),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoubleCutLine extends StatelessWidget {
  final String who;
  final String service;

  const _DoubleCutLine({required this.who, required this.service});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        const Icon(Icons.content_cut, size: 13, color: Palette.inkFaint),
        const SizedBox(width: 6),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$who · ',
                  style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                TextSpan(
                  text: service,
                  style: text.bodyMedium?.copyWith(color: Palette.inkFaint),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _BookingTile extends StatelessWidget {
  final Reservation reservation;
  final Future<void> Function(Reservation)? onCancel;

  const _BookingTile({
    required this.reservation,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final c = statusColors(reservation.status);
    final cancellable = onCancel != null &&
        (reservation.status == 'CONFIRMED' || reservation.status == 'PENDING');

    return Card(
      clipBehavior: Clip.antiAlias,
      // IntrinsicHeight lets the colour-coded date panel stretch to the full
      // height of whatever the content column ends up being.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DatePanel(reservation: reservation, colors: c),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status + cost get top billing on one line.
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        StatusPill(status: reservation.status, colors: c),
                        const SizedBox(width: 8),
                        const Spacer(),
                        // With a referral discount the original is struck
                        // through beside what is actually due, so the saving is
                        // visible rather than just a smaller number.
                        if (reservation.hasDiscount) ...[
                          Text(
                            money(l, l.localeName, reservation.service.price),
                            style: text.bodySmall?.copyWith(
                              color: Palette.inkFaint,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          money(l, l.localeName, reservation.payableAmount),
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: reservation.hasDiscount ? Palette.goldDark : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(reservation.shop.name, style: text.titleLarge),
                    if (reservation.barber != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        l.withBarber(reservation.barber!.name),
                        style: text.bodyMedium?.copyWith(color: Palette.inkSoft),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      reservation.service.name,
                      style: text.bodyMedium?.copyWith(color: Palette.inkFaint),
                    ),
                    if (cancellable) ...[
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton.icon(
                          onPressed: () => onCancel!(reservation),
                          icon: const Icon(Icons.close_rounded, size: 18),
                          label: Text(l.cancelBookingConfirm),
                          style: TextButton.styleFrom(foregroundColor: Palette.error),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Left-hand colour-coded panel: weekday / day / month / time, stacked.
class _DatePanel extends StatelessWidget {
  final Reservation reservation;
  final StatusColors colors;

  const _DatePanel({required this.reservation, required this.colors});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final wall = shopWallTime(reservation.startsAt, reservation.shop.utcOffsetMinutes);
    final weekday = localizedWeekday(l, wall).toUpperCase();
    final day = localizeDigits('${wall.day}', l.localeName);
    final month = localizedMonth(l, wall).toUpperCase();
    final time = clockTime(l, l.localeName, wall.hour * 60 + wall.minute);

    return Container(
      width: 96,
      color: colors.panelBg,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            weekday,
            style: text.labelSmall?.copyWith(color: colors.panelFg, letterSpacing: 1.5),
          ),
          Text(
            day,
            style: text.displaySmall?.copyWith(
              color: colors.panelFg,
              fontWeight: FontWeight.w700,
              height: 1.05,
            ),
          ),
          Text(
            month,
            style: text.labelSmall?.copyWith(color: colors.panelFg, letterSpacing: 1.5),
          ),
          const SizedBox(height: 10),
          Text(
            time,
            style: text.bodySmall?.copyWith(
              color: colors.panelFg,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
