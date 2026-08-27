import 'package:flutter/material.dart';

import '../theme.dart';

/// Standard loading / error / empty scaffolding around FutureBuilder bodies.
class AsyncView<T> extends StatelessWidget {
  final AsyncSnapshot<T> snapshot;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;
  final String emptyMessage;
  final bool Function(T data)? isEmpty;

  /// Optional call to action shown under [emptyMessage] — the way out of an
  /// empty screen (e.g. "book your first cut"). Omitted, the empty state stays
  /// message-only.
  final Widget? emptyAction;

  const AsyncView({
    super.key,
    required this.snapshot,
    required this.builder,
    this.onRetry,
    this.emptyMessage = 'Nothing here yet.',
    this.isEmpty,
    this.emptyAction,
  });

  @override
  Widget build(BuildContext context) {
    // Stale-while-revalidate: once a load has succeeded, keep showing that data
    // while the next request is in flight. FutureBuilder carries the previous
    // snapshot's data across a future swap, so a background refresh no longer
    // blanks the page to a spinner — only a genuine first load (nothing cached
    // yet) does. This is what stops the content "loading every single time"
    // when a tab is reopened.
    if (snapshot.hasData) {
      final cached = snapshot.data as T;
      if (isEmpty?.call(cached) ?? false) return _empty(context);
      return builder(cached);
    }
    if (snapshot.connectionState == ConnectionState.waiting) {
      // RepaintBoundary keeps the spinner's per-frame repaints from dirtying
      // the surrounding page while it animates.
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(48),
          child: RepaintBoundary(child: CircularProgressIndicator()),
        ),
      );
    }
    if (snapshot.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 40, color: Palette.inkFaint),
              const SizedBox(height: 12),
              Text(
                snapshot.error.toString(),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 16),
                OutlinedButton(onPressed: onRetry, child: const Text('TRY AGAIN')),
              ],
            ],
          ),
        ),
      );
    }
    final data = snapshot.data as T;
    if (isEmpty?.call(data) ?? false) return _empty(context);
    return builder(data);
  }

  Widget _empty(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                emptyMessage,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (emptyAction != null) ...[
                const SizedBox(height: 24),
                emptyAction!,
              ],
            ],
          ),
        ),
      );
}
