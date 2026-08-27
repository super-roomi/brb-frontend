import 'package:flutter/material.dart';

import '../api/models.dart';
import '../api/repository.dart';
import '../l10n/app_localizations.dart';
import '../l10n_helpers.dart';
import '../theme.dart';
import '../widgets/async_view.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<({int unread, List<AppNotification> items})> _future =
      Repository.instance.notifications();

  @override
  void initState() {
    super.initState();
    // Opening the screen marks everything read.
    Repository.instance.markNotificationsRead().catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.notifications)),
      body: FutureBuilder<({int unread, List<AppNotification> items})>(
        future: _future,
        builder: (context, snapshot) => AsyncView<({int unread, List<AppNotification> items})>(
          snapshot: snapshot,
          onRetry: () => setState(() => _future = Repository.instance.notifications()),
          isEmpty: (d) => d.items.isEmpty,
          emptyMessage: l.noNotifications,
          builder: (d) => ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: d.items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) => _NotificationTile(n: d.items[i]),
          ),
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification n;

  const _NotificationTile({required this.n});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final accepted = n.type == 'BOOKING_ACCEPTED';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: accepted ? const Color(0xFFD9EFE2) : Palette.error.withValues(alpha: 0.12),
              child: Icon(
                accepted ? Icons.check : Icons.close,
                size: 18,
                color: accepted ? const Color(0xFF1F6F43) : Palette.error,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(n.title, style: text.titleMedium),
                  const SizedBox(height: 4),
                  Text(n.body, style: text.bodyMedium),
                  const SizedBox(height: 6),
                  Text(localizedDateShort(l, n.createdAt), style: text.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
