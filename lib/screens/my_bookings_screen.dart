import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../api/models.dart';
import '../api/repository.dart';
import '../format.dart';
import '../l10n/app_localizations.dart';
import '../l10n_helpers.dart';
import '../state/refresh.dart';
import '../theme.dart';
import '../widgets/async_view.dart';
import '../widgets/shop_image.dart';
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
    final cancellable = onCancel != null &&
        (reservation.status == 'CONFIRMED' || reservation.status == 'PENDING');
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(4)),
              child: SizedBox(
                width: 64,
                height: 64,
                // displayWidth caps the decode at thumbnail size instead of
                // decoding the full-resolution shop photo.
                child: ShopImage(url: reservation.shop.imageUrl, displayWidth: 64),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(reservation.shop.name, style: text.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    reservation.barber != null
                        ? '${reservation.service.name} · ${l.withBarber(reservation.barber!.name)}'
                        : reservation.service.name,
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatShopTime(
                      reservation.startsAt,
                      reservation.shop.utcOffsetMinutes,
                    ),
                    style: text.bodySmall?.copyWith(color: Palette.goldDark),
                  ),
                  if (reservation.status == 'PENDING') ...[
                    const SizedBox(height: 4),
                    Text(l.awaitingApproval, style: text.bodySmall),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _StatusBadge(status: reservation.status),
                      const Spacer(),
                      Text(money(l, l.localeName, reservation.service.price), style: text.titleMedium),
                    ],
                  ),
                  if (cancellable) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => onCancel!(reservation),
                        child: Text(
                          l.cancelBookingConfirm,
                          style: const TextStyle(color: Palette.error),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final label = switch (status) {
      'PENDING' => l.statusPending,
      'DECLINED' => l.statusDeclined,
      _ => statusLabel(l, status),
    };
    final (bg, fg) = switch (status) {
      'CONFIRMED' => (const Color(0xFFD9EFE2), const Color(0xFF1F6F43)),
      'COMPLETED' => (Palette.goldSoft, Palette.goldDark),
      'PENDING' => (const Color(0xFFFDECC8), Palette.goldDark),
      'DECLINED' => (Palette.error.withValues(alpha: 0.12), Palette.error),
      _ => (Palette.border, Palette.inkFaint),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      child: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: fg, letterSpacing: 0.8),
      ),
    );
  }
}
