import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../state/refresh.dart';
import '../widgets/adaptive.dart';
import 'home_screen.dart';
import 'my_bookings_screen.dart';
import 'profile_screen.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;

  void _onSelect(int i) {
    setState(() => _index = i);
    // Reload bookings whenever the user opens that tab, so a booking made
    // moments ago is already there.
    if (i == 1) notifyBookingsChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final body = _LazyIndexedStack(
      index: _index,
      children: const [HomeScreen(), MyBookingsScreen(), ProfileScreen()],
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
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _index,
              onTap: _onSelect,
              items: [
                BottomNavigationBarItem(icon: const Icon(Icons.home_outlined), activeIcon: const Icon(Icons.home), label: l.navHome),
                BottomNavigationBarItem(icon: const Icon(Icons.event_note_outlined), activeIcon: const Icon(Icons.event_note), label: l.navBookings),
                BottomNavigationBarItem(icon: const Icon(Icons.person_outline), activeIcon: const Icon(Icons.person), label: l.navProfile),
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
