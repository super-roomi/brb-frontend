import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../state/auth_controller.dart';
import '../state/locale_controller.dart';
import '../theme.dart';
import 'barber_dashboard_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final user = auth.user;
    final initial = (user?.name?.trim().isNotEmpty ?? false)
        ? user!.name!.trim()[0].toUpperCase()
        : '✂';

    return Scaffold(
      appBar: AppBar(title: Text(l.profileTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 16),
          CircleAvatar(
            radius: 44,
            backgroundColor: Palette.charcoal,
            child: Text(
              initial,
              style: text.headlineMedium?.copyWith(color: Palette.goldSoft),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            user?.name ?? l.welcome,
            style: text.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            user?.email ?? '',
            style: text.bodyMedium,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(height: 32),

          // Barber-only entry point.
          if (auth.isBarber) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Palette.charcoal,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.content_cut, size: 18, color: Palette.goldSoft),
                      const SizedBox(width: 8),
                      Text(
                        l.barberArea,
                        style: text.labelSmall?.copyWith(color: Palette.goldSoft),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.workingAt(auth.barber!.shopName),
                    style: text.bodyMedium?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const BarberDashboardScreen()),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: Palette.gold,
                      foregroundColor: Palette.charcoal,
                      minimumSize: const Size.fromHeight(46),
                    ),
                    child: Text(l.openBarberDashboard),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          Text(l.language, style: text.labelSmall),
          const SizedBox(height: 8),
          _LanguagePicker(),
          const SizedBox(height: 24),

          OutlinedButton(
            onPressed: () => _editName(context),
            child: Text(l.editName),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  title: Text(l.signOutQuestion),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: Text(l.stay),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: Text(l.signOut),
                    ),
                  ],
                ),
              );
              if (confirmed == true && context.mounted) {
                await context.read<AuthController>().signOut();
              }
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: Palette.error,
              side: const BorderSide(color: Palette.error),
            ),
            child: Text(l.signOut),
          ),
        ],
      ),
    );
  }

  Future<void> _editName(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final auth = context.read<AuthController>();
    final controller = TextEditingController(text: auth.user?.name ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Text(l.yourName),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.actionSave),
          ),
        ],
      ),
    );
    if (saved == true && controller.text.trim().length >= 2) {
      try {
        await auth.updateName(controller.text.trim());
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        }
      }
    }
    controller.dispose();
  }
}

class _LanguagePicker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final localeController = context.watch<LocaleController>();
    final current = localeController.locale?.languageCode ??
        Localizations.localeOf(context).languageCode;

    final options = <(String, String)>[
      ('en', l.languageEnglish),
      ('ar', l.languageArabic),
      ('ckb', l.languageKurdish),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (code, label) in options)
          ChoiceChip(
            label: Text(label),
            selected: current == code,
            labelStyle: TextStyle(
              color: current == code ? Colors.white : Palette.ink,
            ),
            onSelected: (_) =>
                context.read<LocaleController>().setLocale(Locale(code)),
          ),
      ],
    );
  }
}
