import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../state/onboarding.dart';
import '../state/refresh.dart';
import '../widgets/adaptive.dart';
import '../widgets/app_bottom_nav.dart';
import 'home_screen.dart';
import 'onboarding_tours.dart';
import 'my_bookings_screen.dart';
import 'profile_screen.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with SingleTickerProviderStateMixin {
  int _index = 0;

  // Drives a short fade-in of the newly selected tab. IndexedStack swaps its
  // child instantly, so this softens the cut without any cross-fade machinery
  // (and without rebuilding the tabs, which would lose their state). Starts
  // settled at 1 so the first frame isn't animated in.
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    // First launch for a customer: run the tour once. Barbers never mount
    // Shell, so they get their own tour on the dashboard instead.
    maybeShowTour(
      context: context,
      flagKey: OnboardingFlags.customerKey,
      slides: customerSlides,
    );
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  void _onSelect(int i) {
    // Re-tapping the current tab shouldn't flash it.
    if (i != _index) _fade.forward(from: 0);
    setState(() => _index = i);
    // Refresh bookings whenever the user opens that tab, so a booking made
    // moments ago is already there — and clear the golden dot now that the
    // user is looking at the up-to-date list. The list keeps showing its
    // previous contents while this refresh runs (see AsyncView), so this is a
    // silent update rather than a spinner.
    if (i == 1) {
      notifyBookingsChanged();
      clearBookingsBadge();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final body = FadeTransition(
      opacity: CurvedAnimation(parent: _fade, curve: Curves.easeOut),
      child: _LazyIndexedStack(
        index: _index,
        children: const [HomeScreen(), MyBookingsScreen(), ProfileScreen()],
      ),
    );
    // LayoutBuilder (not MediaQuery.size) so only the shell relayouts on
    // rotation/resize. Wide windows get a side NavigationRail — the M3
    // pattern for medium+ widths; phones keep the bottom bar. The rail sits
    // at the flow start, so RTL (ar/ckb) mirrors it automatically.
    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= Breakpoints.medium;
        if (!useRail) {
          return Scaffold(
            body: body,
            bottomNavigationBar: ValueListenableBuilder<bool>(
              valueListenable: bookingsBadge,
              builder: (context, hasBadge, _) => AppBottomNav(
                currentIndex: _index,
                onTap: _onSelect,
                items: [
                  AppBottomNavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: l.navHome),
                  AppBottomNavItem(icon: Icons.event_note_outlined, activeIcon: Icons.event_note, label: l.navBookings, showDot: hasBadge),
                  AppBottomNavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: l.navProfile),
                ],
              ),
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
                    icon: const Icon(Icons.home_outlined),
                    selectedIcon: const Icon(Icons.home),
                    label: Text(l.navHome),
                  ),
                  NavigationRailDestination(
                    icon: const Icon(Icons.event_note_outlined),
                    selectedIcon: const Icon(Icons.event_note),
                    label: Text(l.navBookings),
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

/// IndexedStack that only builds a tab the first time it's shown (a plain
/// IndexedStack builds every child up front — here that meant the Bookings and
/// Profile tabs fired their network requests at app start). Once visited, a
/// tab keeps its state like a normal IndexedStack; hidden tabs get their
/// tickers paused via [TickerMode] so nothing animates off-screen.
class _LazyIndexedStack extends StatefulWidget {
  final int index;
  final List<Widget> children;

  const _LazyIndexedStack({required this.index, required this.children});

  @override
  State<_LazyIndexedStack> createState() => _LazyIndexedStackState();
}

class _LazyIndexedStackState extends State<_LazyIndexedStack> {
  late final List<bool> _built =
      List<bool>.generate(widget.children.length, (i) => i == widget.index);

  @override
  Widget build(BuildContext context) {
    _built[widget.index] = true;
    return IndexedStack(
      index: widget.index,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          TickerMode(
            enabled: i == widget.index,
            child: _built[i] ? widget.children[i] : const SizedBox.shrink(),
          ),
      ],
    );
  }
}
