import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api/api_client.dart';
import '../api/repository.dart';
import '../config.dart';
import '../l10n/app_localizations.dart';
import '../state/auth_controller.dart';
import '../state/onboarding.dart';
import '../state/locale_controller.dart';
import 'onboarding_tours.dart';
import '../theme.dart';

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

          // Barber-only: shop identity + the auto-approve control (moved here
          // from the requests queue so the Home tab stays focused on today's
          // work).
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
                ],
              ),
            ),
            const SizedBox(height: 12),
            const _AutoApprovePanel(),
            const SizedBox(height: 24),
          ],

          Text(l.language, style: text.labelSmall),
          const SizedBox(height: 8),
          _LanguagePicker(),
          const SizedBox(height: 24),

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
          // Deliberately wide gap before Delete Account: it sat 4px under Sign
          // out, close enough to hit by accident right after signing out, and
          // the action is irreversible. The extra space (plus a divider) cordons
          // the destructive action off into its own zone.
          const SizedBox(height: 28),
          const Divider(height: 1, color: Palette.border),
          const SizedBox(height: 28),
          // Account deletion, required in-app by App Store guideline 5.1.1(v).
          // Kept lower-key than Sign out since it's irreversible.
          TextButton(
            onPressed: () => _deleteAccount(context),
            style: TextButton.styleFrom(foregroundColor: Palette.error),
            child: Text(l.deleteAccount),
          ),
          const SizedBox(height: 24),
          // Re-run the tour. Uses whichever tour matches this account, so a
          // barber replays the dashboard tour, not the customer one.
          Center(
            child: TextButton.icon(
              onPressed: () => _replayTour(context, auth.barber != null),
              icon: const Icon(Icons.help_outline, size: 18),
              label: Text(l.replayTour),
              style: TextButton.styleFrom(foregroundColor: Palette.inkSoft),
            ),
          ),
          const SizedBox(height: 8),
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
          const SizedBox(height: 8),
          const Center(child: _AppVersion()),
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

  // Clear the seen flag and show the tour straight away, so the tap does
  // something visible rather than only arming a future launch.
  Future<void> _replayTour(BuildContext context, bool isBarber) async {
    final key = isBarber ? OnboardingFlags.barberKey : OnboardingFlags.customerKey;
    await OnboardingFlags.instance.reset(key);
    if (!context.mounted) return;
    await maybeShowTour(
      context: context,
      flagKey: key,
      slides: isBarber ? barberSlides : customerSlides,
    );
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

}

/// The auto-approve switch. Loads its current value from the barber profile
/// and writes changes straight through to the server, reverting on failure.
class _AutoApprovePanel extends StatefulWidget {
  const _AutoApprovePanel();

  @override
  State<_AutoApprovePanel> createState() => _AutoApprovePanelState();
}

class _AutoApprovePanelState extends State<_AutoApprovePanel> {
  bool _value = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    Repository.instance.barberMe().then((b) {
      if (mounted && b != null) setState(() => _value = b.autoApprove);
    }).catchError((_) {}).whenComplete(() {
      if (mounted) setState(() => _loaded = true);
    });
  }

  Future<void> _toggle(bool enabled) async {
    HapticFeedback.selectionClick();
    setState(() => _value = enabled);
    try {
      await Repository.instance.setAutoApprove(enabled);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _value = !enabled); // revert
      context.showErrorSnackBar(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Palette.card,
        border: Border.all(color: Palette.border),
        borderRadius: BorderRadius.circular(8),
      ),
      // The tile paints its ink splash on the nearest Material; the decorated
      // Container above would hide it, so give the tile its own transparent
      // Material clipped to the same rounded shape.
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(8),
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _value,
          onChanged: _loaded ? _toggle : null,
          activeThumbColor: Palette.gold,
          title: Text(l.autoApprove, style: text.titleMedium),
          subtitle: Text(l.autoApproveHint, style: text.bodySmall),
        ),
      ),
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
            onSelected: (_) {
              HapticFeedback.selectionClick();
              context.read<LocaleController>().setLocale(Locale(code));
            },
          ),
      ],
    );
  }
}

/// The running app version, read from the bundle so it always matches the
/// shipped build rather than a hand-maintained constant.
class _AppVersion extends StatelessWidget {
  const _AppVersion();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        final info = snapshot.data;
        if (info == null) return const SizedBox.shrink();
        // e.g. "1.1.1 (14)" — version plus build number.
        return Text(
          l.appVersion('${info.version} (${info.buildNumber})'),
          style: text.bodySmall?.copyWith(color: Palette.inkFaint),
        );
      },
    );
  }
}
