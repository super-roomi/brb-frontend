import 'package:flutter/material.dart';

import '../theme.dart';

/// Standard loading / error / empty scaffolding around FutureBuilder bodies.
class AsyncView<T> extends StatelessWidget {
  final AsyncSnapshot<T> snapshot;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;
  final String emptyMessage;
  final bool Function(T data)? isEmpty;

  const AsyncView({
    super.key,
    required this.snapshot,
    required this.builder,
    this.onRetry,
    this.emptyMessage = 'Nothing here yet.',
    this.isEmpty,
  });

  @override
  Widget build(BuildContext context) {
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
    if (isEmpty?.call(data) ?? false) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            emptyMessage,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }
    return builder(data);
  }
}
