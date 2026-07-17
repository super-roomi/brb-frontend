import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../api/models.dart';
import '../api/repository.dart';
import '../format.dart';
import '../l10n/app_localizations.dart';
import '../l10n_helpers.dart';
import '../theme.dart';
import '../widgets/async_view.dart';
import 'profile_screen.dart';

class BarberDashboardScreen extends StatefulWidget {
  /// When true the dashboard is the app's root for a barber account (no back
  /// button; profile/sign-out reachable from an app-bar action).
  final bool asHome;

  const BarberDashboardScreen({super.key, this.asHome = false});

  @override
  State<BarberDashboardScreen> createState() => _BarberDashboardScreenState();
}

class _BarberDashboardScreenState extends State<BarberDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 4, vsync: this);
  late Future<List<TodayAppointment>> _today = Repository.instance.barberToday();
  late Future<List<BarberRequest>> _requests = Repository.instance.barberRequests();
  late Future<BarberStats> _stats = Repository.instance.barberStats();
  late Future<List<BarberCustomer>> _customers = Repository.instance.barberCustomers();
  int _requestCount = 0;
  bool _autoApprove = false;

  @override
  void initState() {
    super.initState();
    _syncRequestCount();
    Repository.instance.barberMe().then((b) {
      if (mounted && b != null) setState(() => _autoApprove = b.autoApprove);
    }).catchError((_) {});
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _syncRequestCount() {
    _requests.then((r) {
      if (mounted) setState(() => _requestCount = r.length);
    }).catchError((_) {});
  }

  void _reloadAll() {
    setState(() {
      _today = Repository.instance.barberToday();
      _requests = Repository.instance.barberRequests();
      _stats = Repository.instance.barberStats();
      _customers = Repository.instance.barberCustomers();
    });
    _syncRequestCount();
  }

  Future<void> _decide(BarberRequest r, bool accept) async {
    try {
      await Repository.instance.decideRequest(r.id, accept);
      if (mounted) setState(() => _requestCount = (_requestCount - 1).clamp(0, 999));
      _reloadAll();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      _reloadAll();
    }
  }

  Future<void> _toggleAuto(bool enabled) async {
    setState(() => _autoApprove = enabled);
    try {
      await Repository.instance.setAutoApprove(enabled);
      // Enabling confirms the queue → requests empty, today gains appointments.
      _reloadAll();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _autoApprove = !enabled); // revert
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.barberDashboard),
        automaticallyImplyLeading: !widget.asHome,
        actions: widget.asHome
            ? [
                IconButton(
                  tooltip: l.profileTitle,
                  icon: const Icon(Icons.person_outline),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  ),
                ),
              ]
            : null,
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            Tab(text: l.tabToday),
            _BadgeTab(label: l.tabRequests, count: _requestCount),
            Tab(text: l.tabStats),
            Tab(text: l.tabCustomers),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _TodayTab(future: _today, onReload: _reloadAll),
          _RequestsTab(
            future: _requests,
            onReload: _reloadAll,
            onDecide: _decide,
            autoApprove: _autoApprove,
            onToggleAuto: _toggleAuto,
          ),
          _StatsTab(future: _stats, onReload: _reloadAll),
          _CustomersTab(future: _customers, onReload: _reloadAll),
        ],
      ),
    );
  }
}

/// Tab title with a small count pill that always shows (0 when empty).
class _BadgeTab extends StatelessWidget {
  final String label;
  final int count;

  const _BadgeTab({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    final active = count > 0;
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: active ? Palette.gold : Palette.border,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$count',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: active ? Palette.charcoal : Palette.inkFaint,
                    letterSpacing: 0,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---- Today ----

class _TodayTab extends StatelessWidget {
  final Future<List<TodayAppointment>> future;
  final VoidCallback onReload;

  const _TodayTab({required this.future, required this.onReload});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return RefreshIndicator(
      onRefresh: () async => onReload(),
      child: FutureBuilder<List<TodayAppointment>>(
        future: future,
        builder: (context, snapshot) => AsyncView<List<TodayAppointment>>(
          snapshot: snapshot,
          onRetry: onReload,
          isEmpty: (a) => a.isEmpty,
          emptyMessage: l.noAppointmentsToday,
          builder: (appts) => ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            itemCount: appts.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) => _AppointmentCard(appt: appts[i]),
          ),
        ),
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final TodayAppointment appt;

  const _AppointmentCard({required this.appt});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final wall = shopWallTime(appt.startsAt, appt.utcOffsetMinutes);
    // Done appointments are dimmed with a paper-colored veil instead of an
    // Opacity widget — Opacity would saveLayer the whole card on every scroll
    // frame; the veil is a single translucent rect painted over it.
    return Container(
      foregroundDecoration: appt.done
          ? const BoxDecoration(
              color: Color(0x73FAFAFA), // paper @ 45% ≈ old 0.55 opacity
              borderRadius: BorderRadius.all(Radius.circular(8)),
            )
          : null,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Time column.
              SizedBox(
                width: 74,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(clockTime(l, l.localeName, wall.hour * 60 + wall.minute),
                        style: text.titleMedium?.copyWith(color: Palette.goldDark)),
                    Text(l.minutesShort(appt.durationMin), style: text.bodySmall),
                  ],
                ),
              ),
              Container(width: 1, height: 40, color: Palette.border),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(appt.customerName, style: text.titleMedium),
                    const SizedBox(height: 2),
                    Text(appt.serviceName, style: text.bodyMedium),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(money(l, l.localeName, appt.price), style: text.titleMedium),
                  if (appt.done) ...[
                    const SizedBox(height: 4),
                    Text(l.appointmentDone,
                        style: text.labelSmall?.copyWith(color: Palette.inkFaint)),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---- Requests ----

class _RequestsTab extends StatelessWidget {
  final Future<List<BarberRequest>> future;
  final VoidCallback onReload;
  final Future<void> Function(BarberRequest, bool) onDecide;
  final bool autoApprove;
  final Future<void> Function(bool) onToggleAuto;

  const _RequestsTab({
    required this.future,
    required this.onReload,
    required this.onDecide,
    required this.autoApprove,
    required this.onToggleAuto,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        // Auto-approve toggle — always visible above the queue.
        Container(
          margin: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Palette.card,
            border: Border.all(color: Palette.border),
            borderRadius: BorderRadius.circular(8),
          ),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: autoApprove,
            onChanged: onToggleAuto,
            activeThumbColor: Palette.gold,
            title: Text(l.autoApprove, style: text.titleMedium),
            subtitle: Text(l.autoApproveHint, style: text.bodySmall),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => onReload(),
            child: FutureBuilder<List<BarberRequest>>(
              future: future,
              builder: (context, snapshot) => AsyncView<List<BarberRequest>>(
                snapshot: snapshot,
                onRetry: onReload,
                isEmpty: (r) => r.isEmpty,
                emptyMessage: l.noRequests,
                builder: (requests) => ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  itemCount: requests.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) =>
                      _RequestCard(request: requests[i], onDecide: onDecide),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RequestCard extends StatelessWidget {
  final BarberRequest request;
  final Future<void> Function(BarberRequest, bool) onDecide;

  const _RequestCard({required this.request, required this.onDecide});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(request.customerName, style: text.titleMedium),
                      const SizedBox(height: 2),
                      Text('${request.serviceName} · ${l.minutesShort(request.durationMin)}',
                          style: text.bodyMedium),
                    ],
                  ),
                ),
                Text(money(l, l.localeName, request.price), style: text.titleMedium),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.schedule, size: 15, color: Palette.goldDark),
                const SizedBox(width: 6),
                Text(
                  formatShopTime(request.startsAt, request.utcOffsetMinutes),
                  style: text.bodySmall?.copyWith(color: Palette.goldDark),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => onDecide(request, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Palette.error,
                      side: const BorderSide(color: Palette.error),
                      minimumSize: const Size.fromHeight(44),
                    ),
                    child: Text(l.decline),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => onDecide(request, true),
                    style: FilledButton.styleFrom(
                      backgroundColor: Palette.gold,
                      foregroundColor: Palette.charcoal,
                      minimumSize: const Size.fromHeight(44),
                    ),
                    child: Text(l.accept),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---- Stats ----

class _StatsTab extends StatelessWidget {
  final Future<BarberStats> future;
  final VoidCallback onReload;

  const _StatsTab({required this.future, required this.onReload});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => onReload(),
      child: FutureBuilder<BarberStats>(
        future: future,
        builder: (context, snapshot) => AsyncView<BarberStats>(
          snapshot: snapshot,
          onRetry: onReload,
          builder: (data) => _StatsBody(data: data),
        ),
      ),
    );
  }
}

class _StatsBody extends StatelessWidget {
  final BarberStats data;

  const _StatsBody({required this.data});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        Text(data.profile.name, style: text.headlineMedium),
        const SizedBox(height: 4),
        Text(l.workingAt(data.profile.shopName), style: text.bodyMedium),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                value: money(l, l.localeName, data.totalEarnings),
                label: l.totalEarnings,
                highlight: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: _StatTile(value: '${data.totalCuts}', label: l.totalCuts)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _StatTile(value: '${data.todayBookings}', label: l.todayBookings)),
            const SizedBox(width: 12),
            Expanded(child: _StatTile(value: '${data.upcomingBookings}', label: l.upcomingBookings)),
          ],
        ),
        const SizedBox(height: 28),
        Text(l.recentCuts, style: text.labelSmall),
        const SizedBox(height: 8),
        if (data.recent.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(l.noRecentCuts, style: text.bodyMedium),
          )
        else
          for (final cut in data.recent) _RecentRow(cut: cut),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  final bool highlight;

  const _StatTile({required this.value, required this.label, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: highlight ? Palette.charcoal : Palette.card,
        border: Border.all(color: highlight ? Palette.charcoal : Palette.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: text.headlineSmall?.copyWith(
                  color: highlight ? Palette.goldSoft : Palette.ink)),
          const SizedBox(height: 4),
          Text(label,
              style: text.labelSmall?.copyWith(
                  color: highlight ? Colors.white70 : Palette.inkFaint)),
        ],
      ),
    );
  }
}

class _RecentRow extends StatelessWidget {
  final BarberRecentCut cut;

  const _RecentRow({required this.cut});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Palette.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cut.serviceName, style: text.titleMedium),
                const SizedBox(height: 2),
                Text(cut.customerName, style: text.bodySmall),
                const SizedBox(height: 2),
                Text(formatDateShort(cut.startsAt),
                    style: text.bodySmall?.copyWith(color: Palette.goldDark)),
              ],
            ),
          ),
          Text(money(l, l.localeName, cut.price), style: text.titleMedium),
        ],
      ),
    );
  }
}

// ---- Customers ----

class _CustomersTab extends StatelessWidget {
  final Future<List<BarberCustomer>> future;
  final VoidCallback onReload;

  const _CustomersTab({required this.future, required this.onReload});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return RefreshIndicator(
      onRefresh: () async => onReload(),
      child: FutureBuilder<List<BarberCustomer>>(
        future: future,
        builder: (context, snapshot) => AsyncView<List<BarberCustomer>>(
          snapshot: snapshot,
          onRetry: onReload,
          isEmpty: (c) => c.isEmpty,
          emptyMessage: l.noCustomersYet,
          builder: (customers) => ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            itemCount: customers.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) => _CustomerCard(customer: customers[i]),
          ),
        ),
      ),
    );
  }
}

class _CustomerCard extends StatelessWidget {
  final BarberCustomer customer;

  const _CustomerCard({required this.customer});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final initial = customer.name.trim().isNotEmpty ? customer.name.trim()[0].toUpperCase() : '?';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: Palette.charcoal,
              child: Text(initial, style: text.titleMedium?.copyWith(color: Palette.goldSoft)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(customer.name, style: text.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    '${l.visitsCount(customer.visits)} · ${l.lastVisit(formatDateShort(customer.lastVisit))}',
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
            Text(money(l, l.localeName, customer.spent), style: text.titleMedium),
          ],
        ),
      ),
    );
  }
}
