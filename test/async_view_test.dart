import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:barber_mobile/widgets/async_view.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('AsyncView keeps showing data while a refresh is in flight', () {
    testWidgets('first load (no data yet) shows the spinner', (tester) async {
      await tester.pumpWidget(_wrap(AsyncView<List<String>>(
        snapshot: const AsyncSnapshot<List<String>>.waiting(),
        builder: (data) => Text(data.join()),
      )));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('a reload over existing data shows the data, not a spinner',
        (tester) async {
      // This is exactly the snapshot FutureBuilder emits while awaiting a NEW
      // future after a previous one completed.
      await tester.pumpWidget(_wrap(AsyncView<List<String>>(
        snapshot: const AsyncSnapshot<List<String>>.withData(
          ConnectionState.waiting,
          ['booking-1'],
        ),
        builder: (data) => Text(data.join()),
      )));
      expect(find.text('booking-1'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('empty state still wins over stale data when the list is empty',
        (tester) async {
      await tester.pumpWidget(_wrap(AsyncView<List<String>>(
        snapshot: const AsyncSnapshot<List<String>>.withData(
          ConnectionState.waiting,
          <String>[],
        ),
        isEmpty: (d) => d.isEmpty,
        emptyMessage: 'Nothing booked',
        builder: (data) => Text(data.join()),
      )));
      expect(find.text('Nothing booked'), findsOneWidget);
    });
  });

  // The stale-while-revalidate behaviour above only helps if FutureBuilder
  // actually carries the old data across a future swap. It does (it transitions
  // the existing snapshot to `waiting` rather than clearing it) — assert that
  // here so an upstream change to that contract fails loudly instead of
  // silently reintroducing the reload flicker.
  testWidgets('FutureBuilder retains previous data across a future swap',
      (tester) async {
    final first = Completer<List<String>>();
    final second = Completer<List<String>>();
    var future = first.future;
    late StateSetter setOuter;

    await tester.pumpWidget(_wrap(StatefulBuilder(
      builder: (context, setState) {
        setOuter = setState;
        return FutureBuilder<List<String>>(
          future: future,
          builder: (context, snapshot) => AsyncView<List<String>>(
            snapshot: snapshot,
            builder: (data) => Text(data.join()),
          ),
        );
      },
    )));

    first.complete(['first-load']);
    await tester.pump();
    expect(find.text('first-load'), findsOneWidget);

    // Swap in a refresh that hasn't resolved yet — the old list must stay up.
    // Block body, not an arrow: `() => future = ...` returns the Future itself,
    // which setState rejects as an async callback.
    setOuter(() {
      future = second.future;
    });
    await tester.pump();
    expect(find.text('first-load'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    second.complete(['refreshed']);
    await tester.pumpAndSettle();
    expect(find.text('refreshed'), findsOneWidget);
  });
}
