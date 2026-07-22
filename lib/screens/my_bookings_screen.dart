import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../api/api_client.dart';
import '../api/models.dart';
import '../api/repository.dart';
import '../format.dart';
import '../l10n/app_localizations.dart';
import '../l10n_helpers.dart';
import '../state/refresh.dart';
import '../theme.dart';
import '../widgets/async_view.dart';
import 'notifications_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  late Future<List<Reservation>> _upcoming = Repository.instance.myReservations('upcoming');
  late Future<List<Reservation>> _past = Repository.instance.myReservations('past');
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
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _loadUnread() async {
    try {
      final n = await Repository.instance.notifications();
      if (mounted) setState(() => _unread = n.unread);
    } catch (_) {}
  }

  void _reload() {
    if (!mounted) return;
    setState(() {
      _upcoming = Repository.instance.myReservations('upcoming');
      _past = Repository.instance.myReservations('past');
    });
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
            formatShopTime(reservation.startsAt, reservation.shop.utcOffsetMinutes),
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.myBookings),
        actions: [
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
        bottom: TabBar(
          controller: _tabs,
          tabs: [Tab(text: l.upcoming), Tab(text: l.history)],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _BookingList(
            future: _upcoming,
            emptyMessage: l.noUpcoming,
            onReload: _reload,
            onCancel: _cancel,
          ),
          _BookingList(
            future: _past,
            emptyMessage: l.noHistory,
            onReload: _reload,
            onCancel: null,
          ),
        ],
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  final Future<List<Reservation>> future;
  final String emptyMessage;
  final VoidCallback onReload;
  final Future<void> Function(Reservation)? onCancel;

  const _BookingList({
    required this.future,
    required this.emptyMessage,
    required this.onReload,
    required this.onCancel,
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
          builder: (reservations) => ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            itemCount: reservations.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) => _BookingTile(
              reservation: reservations[i],
              onCancel: onCancel,
            ),
          ),
        ),
      ),
    );
  }
}

class _BookingTile extends StatelessWidget {
  final Reservation reservation;
  final Future<void> Function(Reservation)? onCancel;

  const _BookingTile({required this.reservation, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final c = _statusColors(reservation.status);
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
                        _StatusPill(status: reservation.status, colors: c),
                        const SizedBox(width: 8),
                        const Spacer(),
                        Text(
                          money(l, l.localeName, reservation.service.price),
                          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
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
  final _StatusColors colors;

  const _DatePanel({required this.reservation, required this.colors});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final loc = intlLocale(l.localeName);
    final wall = shopWallTime(reservation.startsAt, reservation.shop.utcOffsetMinutes);
    final weekday = DateFormat('EEE', loc).format(wall).toUpperCase();
    final day = localizeDigits(DateFormat('d', loc).format(wall), l.localeName);
    final month = DateFormat('MMM', loc).format(wall).toUpperCase();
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

class _StatusPill extends StatelessWidget {
  final String status;
  final _StatusColors colors;

  const _StatusPill({required this.status, required this.colors});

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

/// Per-status colour set shared by the date panel and the status pill, so the
/// two always read as the same colour. Text tones are picked dark enough to
/// stay legible on their light tinted backgrounds.
class _StatusColors {
  final Color panelBg;
  final Color panelFg;
  final Color pillBg;
  final Color pillFg;

  const _StatusColors({
    required this.panelBg,
    required this.panelFg,
    required this.pillBg,
    required this.pillFg,
  });
}

_StatusColors _statusColors(String status) {
  switch (status) {
    case 'CONFIRMED': // green
      return const _StatusColors(
        panelBg: Color(0xFFE3F3EA),
        panelFg: Color(0xFF1B6B40),
        pillBg: Color(0xFFD9EFE2),
        pillFg: Color(0xFF1F6F43),
      );
    case 'PENDING': // yellow
      return const _StatusColors(
        panelBg: Color(0xFFFBF1C7),
        panelFg: Color(0xFF87680A),
        pillBg: Color(0xFFFBF1C7),
        pillFg: Color(0xFF87680A),
      );
    case 'COMPLETED': // gold
      return const _StatusColors(
        panelBg: Palette.goldSoft,
        panelFg: Palette.goldDark,
        pillBg: Palette.goldSoft,
        pillFg: Palette.goldDark,
      );
    case 'CANCELLED': // red
    case 'DECLINED': // red
      return const _StatusColors(
        panelBg: Color(0xFFF7E3E3),
        panelFg: Color(0xFF9B1C1C),
        pillBg: Color(0xFFF6DEDE),
        pillFg: Color(0xFF9B1C1C),
      );
    default:
      return const _StatusColors(
        panelBg: Palette.border,
        panelFg: Palette.inkFaint,
        pillBg: Palette.border,
        pillFg: Palette.inkFaint,
      );
  }
}
