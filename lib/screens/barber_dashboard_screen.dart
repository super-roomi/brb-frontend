import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/api_client.dart';
import '../api/models.dart';
import '../api/repository.dart';
import '../format.dart';
import '../l10n/app_localizations.dart';
import '../l10n_helpers.dart';
import '../state/onboarding.dart';
import '../state/refresh.dart';
import '../theme.dart';
import '../widgets/adaptive.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/async_view.dart';
import '../widgets/booking_status.dart';
import 'onboarding_tours.dart';
import 'profile_screen.dart';

/// A value that is loading, loaded, or failed — held in state (not as a Future)
/// so an automatic refresh can swap the value in without the FutureBuilder
/// "flash back to spinner" that tore the list down on every reload. That flash
/// is invisible on a once-per-open load but would strobe the screen on the
/// timer- and push-driven refreshes the barber Home now does.
class _Loadable<T> {
  final T? data;
  final Object? error;

  const _Loadable.loading() : data = null, error = null;
  const _Loadable.done(this.data) : error = null;
  const _Loadable.failed(this.error) : data = null;

  bool get isLoading => data == null && error == null;

  /// An error is only fatal when there's nothing already on screen: a failed
  /// background refresh keeps the last good data visible instead.
  bool get isError => data == null && error != null;
}

/// The barber's app. It is the account's root (a barber never sees the customer
/// [Shell]), so it owns a bottom navigation bar with four destinations:
///
///  * Home — new requests on top, then today's reservations.
///  * Stats — lifetime performance figures.
///  * Customers — everyone who has completed a visit.
///  * Profile — barber info, the auto-approve switch, and account actions.
class BarberDashboardScreen extends StatefulWidget {
  /// Retained for the existing call site (main.dart). The dashboard is always
  /// the root now, so this no longer changes the layout.
  final bool asHome;

  const BarberDashboardScreen({super.key, this.asHome = true});

  @override
  State<BarberDashboardScreen> createState() => _BarberDashboardScreenState();
}

class _BarberDashboardScreenState extends State<BarberDashboardScreen>
    with WidgetsBindingObserver {
  int _index = 0;

  // Home data (requests + today) is held as resolved state rather than a Future
  // rebuilt on each reload — see [_Loadable]. Stats and customers stay
  // Future-based: they're off the Home tab and only reload on a user action.
  _Loadable<List<BarberRequest>> _requests = const _Loadable.loading();
  _Loadable<List<TodayAppointment>> _today = const _Loadable.loading();
  int _requestCount = 0;

  late Future<BarberStats> _stats = Repository.instance.barberStats();
  late Future<List<BarberCustomer>> _customers = Repository.instance
      .barberCustomers();

  // New requests must surface on their own — no pull-to-refresh. Three
  // cooperating triggers make that dependable:
  //   1. Push — a NEW_RESERVATION FCM message bumps [barberRequestsRefresh]
  //      (see push_service.dart). The instant path, when push is working.
  //   2. Poll — a timer re-pulls the queue every [_pollInterval] while the app
  //      is foregrounded. The fallback for when push is unconfigured, denied,
  //      or simply slow.
  //   3. Resume — returning to the foreground re-pulls at once, catching
  //      anything that arrived while the app was backgrounded.
  static const _pollInterval = Duration(seconds: 20);
  Timer? _poll;
  bool _loadingHome = false;
  bool _reloadPending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    barberRequestsRefresh.addListener(_onPushedRequest);
    // First launch for a barber: their own short tour of the dashboard.
    maybeShowTour(
      context: context,
      flagKey: OnboardingFlags.barberKey,
      slides: barberSlides,
    );
    _loadHome();
    _startPolling();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    barberRequestsRefresh.removeListener(_onPushedRequest);
    _poll?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadHome(background: true); // catch requests that landed while away
      _startPolling();
    } else if (state == AppLifecycleState.paused) {
      // Don't poll (or drain battery) in the background — resume re-pulls.
      _poll?.cancel();
      _poll = null;
    }
  }

  void _startPolling() {
    _poll?.cancel();
    _poll = Timer.periodic(_pollInterval, (_) => _loadHome(background: true));
  }

  void _onPushedRequest() => _loadHome(background: true);

  /// Pulls the requests queue and today's appointments together.
  ///
  /// [background] true = an automatic refresh (poll / push / resume): keep
  /// whatever is already on screen if the fetch fails, so a dropped poll never
  /// replaces the list with an error. false = first load or explicit pull,
  /// where surfacing the error (when there's nothing to show) is right.
  Future<void> _loadHome({bool background = false}) async {
    if (_loadingHome) {
      // A refresh is already running. Remember that another was asked for so a
      // push arriving mid-poll isn't dropped, then run it once this one ends.
      _reloadPending = true;
      return;
    }
    _loadingHome = true;
    try {
      final results = await Future.wait([
        Repository.instance.barberRequests(),
        Repository.instance.barberToday(),
      ]);
      if (!mounted) return;
      final requests = results[0] as List<BarberRequest>;
      final today = results[1] as List<TodayAppointment>;
      setState(() {
        _requests = _Loadable.done(requests);
        _today = _Loadable.done(today);
        _requestCount = requests.length;
      });
    } catch (e) {
      if (!mounted) return;
      // Only show the error where there's nothing already displayed.
      setState(() {
        if (_requests.data == null) _requests = _Loadable.failed(e);
        if (_today.data == null) _today = _Loadable.failed(e);
      });
    } finally {
      _loadingHome = false;
      // A trigger fired while we were busy — honour it now, coalesced into one
      // follow-up. Always background: it stands in for a push/poll/resume.
      if (_reloadPending && mounted) {
        _reloadPending = false;
        unawaited(_loadHome(background: true));
      }
    }
  }

  void _reloadStats() =>
      setState(() => _stats = Repository.instance.barberStats());

  void _reloadCustomers() =>
      setState(() => _customers = Repository.instance.barberCustomers());

  /// After a decision the queue shrinks and the day's figures shift, so re-pull
  /// Home and refresh the (currently unseen) stats/customers tabs too.
  void _reloadAfterDecision() {
    _loadHome(background: true);
    setState(() {
      _stats = Repository.instance.barberStats();
      _customers = Repository.instance.barberCustomers();
    });
  }

  Future<void> _decide(BarberRequest r, bool accept) async {
    final l = AppLocalizations.of(context);
    try {
      await Repository.instance.decideRequest(r.id, accept);
      if (mounted) {
        // Drop the handled request from the visible queue right away; the
        // background reload below reconciles with the server.
        setState(() {
          final current = _requests.data;
          if (current != null) {
            final remaining = current.where((x) => x.id != r.id).toList();
            _requests = _Loadable.done(remaining);
            _requestCount = remaining.length;
          }
        });
        // Confirm the decision — the queue item vanishes, so an explicit
        // acknowledgement keeps the barber sure the tap registered.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(accept ? l.requestAccepted : l.requestDeclined),
          ),
        );
      }
      _reloadAfterDecision();
    } on ApiException catch (e) {
      if (!mounted) return;
      context.showErrorSnackBar(localizedError(AppLocalizations.of(context), e));
      _reloadAfterDecision();
    }
  }

  void _onSelect(int i) {
    setState(() => _index = i);
    // Refresh the tab being entered so it reflects anything that changed while
    // the barber was on another tab.
    switch (i) {
      case 0:
        _loadHome(background: true);
      case 1:
        _reloadStats();
      case 2:
        _reloadCustomers();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final body = IndexedStack(
      index: _index,
      children: [
        _HomeTab(
          requests: _requests,
          today: _today,
          onRefresh: () => _loadHome(),
          onDecide: _decide,
        ),
        _StatsTab(future: _stats, onReload: _reloadStats),
        _CustomersTab(future: _customers, onReload: _reloadCustomers),
        const ProfileScreen(),
      ],
    );

    // Mirrors the customer Shell: phones keep the bottom bar, medium+ windows
    // get a rail. LayoutBuilder (not MediaQuery.size) so only this subtree
    // relayouts on rotation/resize, and the rail sits at the flow start so RTL
    // mirrors it automatically.
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < Breakpoints.medium) {
          return Scaffold(
            body: body,
            bottomNavigationBar: AppBottomNav(
              currentIndex: _index,
              onTap: _onSelect,
              items: [
                AppBottomNavItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  label: l.navHome,
                  showDot: _requestCount > 0,
                ),
                AppBottomNavItem(
                  icon: Icons.insights_outlined,
                  activeIcon: Icons.insights,
                  label: l.tabStats,
                ),
                AppBottomNavItem(
                  icon: Icons.people_outline,
                  activeIcon: Icons.people,
                  label: l.tabCustomers,
                ),
                AppBottomNavItem(
                  icon: Icons.person_outline,
                  activeIcon: Icons.person,
                  label: l.navProfile,
                ),
              ],
            ),
          );
        }
        return Scaffold(
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: _index,
                onDestinationSelected: _onSelect,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  NavigationRailDestination(
                    icon: Badge(
                      isLabelVisible: _requestCount > 0,
                      backgroundColor: Palette.gold,
                      child: const Icon(Icons.home_outlined),
                    ),
                    selectedIcon: const Icon(Icons.home),
                    label: Text(l.navHome),
                  ),
                  NavigationRailDestination(
                    icon: const Icon(Icons.insights_outlined),
                    selectedIcon: const Icon(Icons.insights),
                    label: Text(l.tabStats),
                  ),
                  NavigationRailDestination(
                    icon: const Icon(Icons.people_outline),
                    selectedIcon: const Icon(Icons.people),
                    label: Text(l.tabCustomers),
                  ),
                  NavigationRailDestination(
                    icon: const Icon(Icons.person_outline),
                    selectedIcon: const Icon(Icons.person),
                    label: Text(l.navProfile),
                  ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}

/// How far off a booking is, in words: "Now" / "in 25 min" / "in 3 h" /
/// "in 2 d", or "In progress" once its start time has passed. Compared as UTC
/// instants so the shop's fixed offset never enters the arithmetic.
String relativeStart(
  AppLocalizations l,
  String localeName,
  DateTime startsAtUtc,
  DateTime nowUtc,
) {
  final diff = startsAtUtc.toUtc().difference(nowUtc);
  if (diff.isNegative) return l.inProgressLabel;
  final minutes = diff.inMinutes;
  if (minutes < 1) return l.startingNow;
  if (minutes < 60) {
    return l.startsInMin(localizeDigits('$minutes', localeName));
  }
  if (diff.inHours < 24) {
    return l.startsInHours(localizeDigits('${diff.inHours}', localeName));
  }
  return l.startsInDays(localizeDigits('${diff.inDays}', localeName));
}

/// Small gold pill carrying a countdown / urgency label.
class _WhenPill extends StatelessWidget {
  final String label;
  final bool strong;

  const _WhenPill({required this.label, this.strong = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: strong ? Palette.gold : Palette.paper,
        border: Border.all(color: strong ? Palette.gold : Palette.borderStrong),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: strong ? Palette.charcoal : Palette.inkSoft,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

// ---- Shared section scaffolding ----

/// A slim inline loader for a Home section — small and left-of-centre so it
/// doesn't dominate the page the way the full-screen spinner would.
class _SectionLoader extends StatelessWidget {
  const _SectionLoader();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 28),
    child: Center(
      child: SizedBox(
        width: 22,
        height: 22,
        child: RepaintBoundary(
          child: CircularProgressIndicator(strokeWidth: 2.4),
        ),
      ),
    ),
  );
}

class _SectionError extends StatelessWidget {
  final VoidCallback onRetry;

  const _SectionError({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: Column(
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 30,
              color: Palette.inkFaint,
            ),
            const SizedBox(height: 10),
            OutlinedButton(onPressed: onRetry, child: Text(l.actionTryAgain)),
          ],
        ),
      ),
    );
  }
}

class _EmptyNote extends StatelessWidget {
  final String text;

  const _EmptyNote({required this.text});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 20),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyMedium,
    ),
  );
}

/// Small count pill reused across the section headers (gold when non-empty).
class _CountPill extends StatelessWidget {
  final int count;

  const _CountPill({required this.count});

  @override
  Widget build(BuildContext context) {
    final active = count > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
    );
  }
}

// ---- Home (Requests + Today) ----

class _HomeTab extends StatelessWidget {
  final _Loadable<List<BarberRequest>> requests;
  final _Loadable<List<TodayAppointment>> today;
  final Future<void> Function() onRefresh;
  final Future<void> Function(BarberRequest, bool) onDecide;

  const _HomeTab({
    required this.requests,
    required this.today,
    required this.onRefresh,
    required this.onDecide,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.navHome),
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: onRefresh,
        child: ContentWidth(
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              _RequestsSection(
                state: requests,
                onDecide: onDecide,
                onRetry: onRefresh,
              ),
              // A full-bleed rule + generous spacing keeps the two sections
              // unmistakably distinct.
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Divider(height: 1),
              ),
              _TodaySection(state: today, onRetry: onRefresh),
            ],
          ),
        ),
      ),
    );
  }
}

/// Header row shared by both Home sections: an uppercase title, a count pill,
/// and an optional trailing widget (e.g. potential earnings).
class _SectionHeader extends StatelessWidget {
  final String title;
  final int? count;
  final Widget? trailing;

  const _SectionHeader({required this.title, this.count, this.trailing});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Text(title.toUpperCase(), style: text.labelSmall),
        if (count != null) ...[
          const SizedBox(width: 8),
          _CountPill(count: count!),
        ],
        const Spacer(),
        ?trailing,
      ],
    );
  }
}

class _RequestsSection extends StatelessWidget {
  final _Loadable<List<BarberRequest>> state;
  final Future<void> Function(BarberRequest, bool) onDecide;
  final VoidCallback onRetry;

  const _RequestsSection({
    required this.state,
    required this.onDecide,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final loading = state.isLoading;
    final error = state.isError;
    final requests = state.data ?? const <BarberRequest>[];
    final potential = requests.fold<int>(0, (sum, r) => sum + r.price);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: l.newRequests,
          count: (loading || error) ? null : requests.length,
          trailing: requests.isEmpty
              ? null
              : Text(
                  '+${money(l, l.localeName, potential)}',
                  style: text.labelLarge?.copyWith(color: Palette.goldDark),
                ),
        ),
        const SizedBox(height: 12),
        if (loading)
          const _SectionLoader()
        else if (error)
          _SectionError(onRetry: onRetry)
        else if (requests.isEmpty)
          _EmptyNote(text: l.noRequests)
        else
          for (int i = 0; i < requests.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _RequestCard(request: requests[i], onDecide: onDecide),
          ],
      ],
    );
  }
}

/// Stateful so the card can lock itself while a decision is in flight — the
/// buttons stayed live during the await before, so an impatient double-tap
/// fired the call twice and the second one came back as an error.
class _RequestCard extends StatefulWidget {
  final BarberRequest request;
  final Future<void> Function(BarberRequest, bool) onDecide;

  const _RequestCard({required this.request, required this.onDecide});

  @override
  State<_RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<_RequestCard> {
  bool _busy = false;

  Future<void> _run(bool accept) async {
    HapticFeedback.lightImpact();
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onDecide(widget.request, accept);
    } finally {
      // The parent reloads on success, which usually disposes this card.
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Declining is irreversible and the customer hears about it, so it gets a
  /// confirmation step. Accepting — the common, expected outcome — stays a
  /// single tap, which is what keeps approvals prompt.
  Future<void> _confirmDecline() async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Text(l.declineQuestion),
        content: Text(
          l.declineBody(
            widget.request.customerName,
            widget.request.serviceName,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              l.decline,
              style: const TextStyle(color: Palette.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) await _run(false);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final r = widget.request;
    final nowUtc = DateTime.now().toUtc();
    final when = relativeStart(l, l.localeName, r.startsAt, nowUtc);
    // Anything inside two hours is effectively "decide now" — flag it loudly.
    final soon =
        r.startsAt.toUtc().difference(nowUtc) < const Duration(hours: 2);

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
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              r.customerName,
                              style: text.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (r.isDouble) ...[
                            const SizedBox(width: 6),
                            const _DoubleBadge(),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${r.serviceName} · ${l.minutesShort(r.durationMin)}',
                        style: text.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(money(l, l.localeName, r.price), style: text.titleMedium),
              ],
            ),
            const SizedBox(height: 10),
            // Absolute time answers "when", the pill answers "how soon" — the
            // part that decides whether this needs attention right now.
            Row(
              children: [
                const Icon(Icons.schedule, size: 15, color: Palette.goldDark),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    localizedShopDateTime(l, r.startsAt, r.utcOffsetMinutes),
                    style: text.bodySmall?.copyWith(color: Palette.goldDark),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                _WhenPill(label: when, strong: soon),
              ],
            ),
            const SizedBox(height: 14),
            // Accept is the common, expected action, so it carries the visual
            // weight (filled gold, wider); decline is a quieter secondary
            // control. This removes the "which button?" hesitation on the
            // fast, repeated path of taking appointments.
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: _busy ? null : () => _run(true),
                    icon: _busy
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Palette.charcoal,
                            ),
                          )
                        : const Icon(Icons.check, size: 18),
                    label: Text(l.accept),
                    style: FilledButton.styleFrom(
                      backgroundColor: Palette.gold,
                      foregroundColor: Palette.charcoal,
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    onPressed: _busy ? null : _confirmDecline,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Palette.error,
                      side: const BorderSide(color: Palette.border),
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: Text(l.decline),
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

class _TodaySection extends StatelessWidget {
  final _Loadable<List<TodayAppointment>> state;
  final VoidCallback onRetry;

  const _TodaySection({required this.state, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final loading = state.isLoading;
    final error = state.isError;
    final appts = state.data ?? const <TodayAppointment>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: l.todaysReservations,
          count: (loading || error) ? null : appts.length,
        ),
        const SizedBox(height: 12),
        if (loading)
          const _SectionLoader()
        else if (error)
          _SectionError(onRetry: onRetry)
        else ...[
          // What the barber actually acts on — who is next — leads the
          // section; the day's totals sit underneath as context.
          _NextUpCard(appts: appts),
          const SizedBox(height: 12),
          _TodayMetrics(appts: appts),
          if (appts.isEmpty)
            _EmptyNote(text: l.noAppointmentsToday)
          else
            for (final a in appts) ...[
              const SizedBox(height: 12),
              _AppointmentCard(appt: a),
            ],
        ],
      ],
    );
  }
}

/// The hero of the Today section: the one appointment the barber is working
/// toward right now — time, countdown, who, what, and how much — so "who's
/// next?" is answered without reading the list at all.
///
/// Stateful because the countdown has to stay honest while the screen sits
/// open on the counter; a timer re-renders it every 30 s.
class _NextUpCard extends StatefulWidget {
  final List<TodayAppointment> appts;

  const _NextUpCard({required this.appts});

  @override
  State<_NextUpCard> createState() => _NextUpCardState();
}

class _NextUpCardState extends State<_NextUpCard> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  /// The earliest appointment still to be served. Sorted defensively rather
  /// than trusting the server's order.
  TodayAppointment? get _next {
    final pending = widget.appts.where((a) => !a.done).toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return pending.isEmpty ? null : pending.first;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final next = _next;

    // Nothing left to serve — a quiet, low-contrast card. No action needed, so
    // it deliberately does not compete with the request queue above.
    if (next == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        decoration: BoxDecoration(
          color: Palette.card,
          border: Border.all(color: Palette.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.check_circle_outline,
              size: 20,
              color: Palette.inkFaint,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.appts.isEmpty
                    ? l.noAppointmentsToday
                    : l.nothingLeftToday,
                style: text.titleMedium?.copyWith(color: Palette.inkSoft),
              ),
            ),
          ],
        ),
      );
    }

    final wall = shopWallTime(next.startsAt, next.utcOffsetMinutes);
    final nowUtc = DateTime.now().toUtc();
    final when = relativeStart(l, l.localeName, next.startsAt, nowUtc);

    return Semantics(
      // One spoken sentence instead of six disconnected fragments.
      label:
          '${l.nextUp}: ${next.customerName}, ${next.serviceName}, '
          '${clockTime(l, l.localeName, wall.hour * 60 + wall.minute)}, $when',
      container: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        decoration: BoxDecoration(
          color: Palette.charcoal,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  l.nextUp.toUpperCase(),
                  style: text.labelSmall?.copyWith(color: Palette.goldSoft),
                ),
                const Spacer(),
                _WhenPill(label: when, strong: true),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  clockTime(l, l.localeName, wall.hour * 60 + wall.minute),
                  style: text.displaySmall?.copyWith(
                    color: Palette.goldSoft,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  l.minutesShort(next.durationMin),
                  style: text.bodyMedium?.copyWith(color: Colors.white54),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              next.customerName,
              style: text.titleLarge?.copyWith(color: Colors.white),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Expanded(
                  child: Text(
                    next.serviceName,
                    style: text.bodyMedium?.copyWith(color: Colors.white70),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  money(l, l.localeName, next.price),
                  style: text.titleMedium?.copyWith(color: Palette.goldSoft),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The day's totals — reservations booked, money expected, how many are done.
/// Context rather than a call to action, so it reads as a quiet strip beneath
/// the next-up card instead of competing with it.
class _TodayMetrics extends StatelessWidget {
  final List<TodayAppointment> appts;

  const _TodayMetrics({required this.appts});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final count = appts.length;
    final doneCount = appts.where((a) => a.done).length;
    final expected = appts.fold<int>(0, (sum, a) => sum + a.price);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
      decoration: BoxDecoration(
        color: Palette.card,
        border: Border.all(color: Palette.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _Metric(value: '$count', label: l.reservationsLabel),
          const _MetricDivider(),
          _Metric(
            value: money(l, l.localeName, expected),
            label: l.expectedToday,
            accent: true,
          ),
          const _MetricDivider(),
          _Metric(value: '$doneCount/$count', label: l.appointmentDone),
        ],
      ),
    );
  }
}

class _MetricDivider extends StatelessWidget {
  const _MetricDivider();

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 30, color: Palette.border);
}

class _Metric extends StatelessWidget {
  final String value;
  final String label;
  final bool accent;

  const _Metric({
    required this.value,
    required this.label,
    this.accent = false,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: text.titleMedium?.copyWith(
                  color: accent ? Palette.goldDark : Palette.ink,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: text.bodySmall,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// Mirrors the customer's booking tile: a colour-coded time panel down the
/// leading edge, then the status pill and price on one line above the details.
/// Same [statusColors] table drives both, so a completed cut is the same gold
/// on the barber's screen as on the customer's.
///
/// A today appointment carries a `done` flag rather than a status string, so it
/// maps onto the two states that can actually occur in a day view.
/// Small gold "DOUBLE" tag marking one cut of a book-for-two pair, so the
/// barber can see at a glance it is a discounted two-person visit.
class _DoubleBadge extends StatelessWidget {
  const _DoubleBadge();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: Palette.goldSoft,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        l.doubleBadge,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Palette.goldDark,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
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
    final status = appt.done ? 'COMPLETED' : 'CONFIRMED';
    final c = statusColors(status);

    return Card(
      clipBehavior: Clip.antiAlias,
      // IntrinsicHeight lets the colour-coded panel stretch to the full height
      // of whatever the content column ends up being.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TimePanel(appt: appt, colors: c),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status + cost get top billing on one line.
                    Row(
                      children: [
                        StatusPill(status: status, colors: c),
                        if (appt.isDouble) ...[
                          const SizedBox(width: 6),
                          const _DoubleBadge(),
                        ],
                        const Spacer(),
                        Text(
                          money(l, l.localeName, appt.price),
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      appt.customerName,
                      style: text.titleLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      appt.serviceName,
                      style: text.bodyMedium?.copyWith(color: Palette.inkFaint),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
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

/// The barber's counterpart to the customer card's date panel. Every row here
/// is already today, so the weekday/day/month stack would be three lines of
/// noise — it carries the start time and duration instead.
class _TimePanel extends StatelessWidget {
  final TodayAppointment appt;
  final StatusColors colors;

  const _TimePanel({required this.appt, required this.colors});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final wall = shopWallTime(appt.startsAt, appt.utcOffsetMinutes);
    final minuteOfDay = wall.hour * 60 + wall.minute;

    return Container(
      width: 96,
      color: colors.panelBg,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              clockHourMinute(l.localeName, minuteOfDay),
              style: text.headlineSmall?.copyWith(
                color: colors.panelFg,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
          ),
          Text(
            clockPeriod(l, minuteOfDay),
            style: text.labelSmall?.copyWith(
              color: colors.panelFg,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l.minutesShort(appt.durationMin),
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

// ---- Stats ----

class _StatsTab extends StatelessWidget {
  final Future<BarberStats> future;
  final VoidCallback onReload;

  const _StatsTab({required this.future, required this.onReload});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.tabStats), automaticallyImplyLeading: false),
      body: RefreshIndicator(
        onRefresh: () async => onReload(),
        child: FutureBuilder<BarberStats>(
          future: future,
          builder: (context, snapshot) => AsyncView<BarberStats>(
            snapshot: snapshot,
            onRetry: onReload,
            builder: (data) => _StatsBody(data: data),
          ),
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
    final avgPerCut = data.totalCuts > 0
        ? data.totalEarnings ~/ data.totalCuts
        : 0;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        Text(data.profile.name, style: text.headlineMedium),
        const SizedBox(height: 4),
        Text(l.workingAt(data.profile.shopName), style: text.bodyMedium),
        const SizedBox(height: 24),
        // Lifetime earnings is the single most-watched figure, so it spans the
        // full width as the hero of the grid.
        _StatTile(
          value: money(l, l.localeName, data.totalEarnings),
          label: l.totalEarnings,
          highlight: true,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatTile(value: '${data.totalCuts}', label: l.totalCuts),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                value: money(l, l.localeName, avgPerCut),
                label: l.avgPerCut,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                value: '${data.todayBookings}',
                label: l.todayBookings,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                value: '${data.upcomingBookings}',
                label: l.upcomingBookings,
              ),
            ),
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

  const _StatTile({
    required this.value,
    required this.label,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: highlight ? Palette.charcoal : Palette.card,
        border: Border.all(
          color: highlight ? Palette.charcoal : Palette.border,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: text.headlineSmall?.copyWith(
              color: highlight ? Palette.goldSoft : Palette.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: text.labelSmall?.copyWith(
              color: highlight ? Colors.white70 : Palette.inkFaint,
            ),
          ),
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
                Text(
                  localizedDateShort(l, cut.startsAt),
                  style: text.bodySmall?.copyWith(color: Palette.goldDark),
                ),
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
    return Scaffold(
      appBar: AppBar(
        title: Text(l.tabCustomers),
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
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
              itemBuilder: (context, i) =>
                  _CustomerCard(customer: customers[i]),
            ),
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
    final initial = customer.name.trim().isNotEmpty
        ? customer.name.trim()[0].toUpperCase()
        : '?';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: Palette.charcoal,
              child: Text(
                initial,
                style: text.titleMedium?.copyWith(color: Palette.goldSoft),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(customer.name, style: text.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    '${l.visitsCount(customer.visits)} · ${l.lastVisit(localizedDateShort(l, customer.lastVisit))}',
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
            Text(
              money(l, l.localeName, customer.spent),
              style: text.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
