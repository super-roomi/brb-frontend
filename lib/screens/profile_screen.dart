import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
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
          const SizedBox(height: 4),
          // Account deletion, required in-app by App Store guideline 5.1.1(v).
          // Kept lower-key than Sign out since it's irreversible.
          TextButton(
            onPressed: () => _deleteAccount(context),
            style: TextButton.styleFrom(foregroundColor: Palette.error),
            child: Text(l.deleteAccount),
          ),
          const SizedBox(height: 24),
          // Legal — the privacy policy must be reachable from within the app.
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton(
                onPressed: () => _openUrl(context, privacyPolicyUrl),
                child: Text(l.privacyPolicy),
              ),
              Text('·', style: text.bodyMedium?.copyWith(color: Palette.inkFaint)),
              TextButton(
                onPressed: () => _openUrl(context, termsUrl),
                child: Text(l.termsOfService),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Text(l.deleteAccount),
        content: Text(l.deleteAccountBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              l.deleteAccountConfirm,
              style: const TextStyle(color: Palette.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      // On success the AuthController drops to signed-out and AuthGate swaps in
      // the login screen, disposing this one.
      await context.read<AuthController>().deleteAccount();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).deleteAccountFailed)),
        );
      }
    }
  }

  Future<void> _openUrl(BuildContext context, String url) async {
    final opened =
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).serverUnreachable)),
      );
    }
  }

  Future<void> _editName(BuildContext context) async {
    final auth = context.read<AuthController>();
    // The dialog owns its own TextEditingController and disposes it in its
    // State.dispose(), so the controller is torn down with the dialog element
    // (in the right order) instead of being disposed here while the dialog's
    // exit animation — and its still-mounted TextField — is mid-flight.
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(initial: auth.user?.name ?? ''),
    );
    if (newName != null && newName.length >= 2) {
      try {
        await auth.updateName(newName);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        }
      }
    }
  }
}

class _EditNameDialog extends StatefulWidget {
  final String initial;

  const _EditNameDialog({required this.initial});

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_controller.text.trim());

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      title: Text(l.yourName),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.actionCancel),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(l.actionSave),
        ),
      ],
    );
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
