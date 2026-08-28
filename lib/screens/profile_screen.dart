import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api/api_client.dart';
import '../api/repository.dart';
import '../config.dart';
import '../l10n/app_localizations.dart';
import '../l10n_helpers.dart';
import '../state/auth_controller.dart';
import '../state/onboarding.dart';
import 'onboarding_tours.dart';
import '../theme.dart';
import '../widgets/language_picker.dart';
import '../widgets/sign_in_gate.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);

    // A guest has no account to show, but this is still the only settings
    // surface — keep the language picker reachable (it isn't personal data, and
    // otherwise the choice would be stranded on the login screen) and offer
    // sign-in for everything else.
    if (auth.isGuest) {
      return Scaffold(
        appBar: AppBar(title: Text(l.profileTitle)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            _sectionLabel(context, l.language),
            _card(children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: LanguagePicker(),
              ),
            ]),
            const SizedBox(height: 32),
            SignInPrompt(message: l.signInForProfile),
          ],
        ),
      );
    }

    final user = auth.user;
    final initial = (user?.name?.trim().isNotEmpty ?? false)
        ? user!.name!.trim()[0].toUpperCase()
        : '✂';

    return Scaffold(
      appBar: AppBar(title: Text(l.profileTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          // ---- Identity header ----
          _card(children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Palette.charcoal,
                    child: Text(
                      initial,
                      style: text.headlineMedium?.copyWith(color: Palette.goldSoft),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user?.name ?? l.welcome,
                    style: text.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  if ((user?.email ?? '').isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      user!.email,
                      style: text.bodyMedium?.copyWith(color: Palette.inkSoft),
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.ltr,
                    ),
                  ],
                ],
              ),
            ),
          ]),

          // ---- Barber area (barbers only) ----
          if (auth.isBarber) ...[
            _sectionLabel(context, l.barberArea),
            _card(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                child: Row(
                  children: [
                    const Icon(Icons.content_cut, size: 18, color: Palette.gold),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l.workingAt(auth.barber!.shopName),
                        style: text.titleMedium,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Palette.border),
              const _AutoApprovePanel(),
            ]),
          ],

          // ---- Language ----
          _sectionLabel(context, l.language),
          _card(children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: LanguagePicker(),
            ),
          ]),

          // ---- Help ----
          _sectionLabel(context, l.sectionSupport),
          _card(children: [
            _tile(
              context,
              icon: Icons.help_outline,
              title: l.replayTour,
              onTap: () => _replayTour(context, auth.barber != null),
            ),
          ]),

          // ---- Account: sign out + the irreversible delete, cordoned together
          // in their own destructive-tinted group. ----
          _sectionLabel(context, l.sectionAccount),
          _card(children: [
            _tile(
              context,
              icon: Icons.logout,
              title: l.signOut,
              color: Palette.error,
              onTap: () => _confirmSignOut(context),
            ),
            const Divider(height: 1, color: Palette.border),
            _tile(
              context,
              icon: Icons.delete_outline,
              title: l.deleteAccount,
              color: Palette.error,
              onTap: () => _deleteAccount(context),
            ),
          ]),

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
          const SizedBox(height: 8),
          const Center(child: _AppVersion()),
        ],
      ),
    );
  }

  // A section header: a quiet uppercase-weight label sitting above its card.
  Widget _sectionLabel(BuildContext context, String label) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Palette.inkFaint,
                letterSpacing: 1,
              ),
        ),
      );

  // A rounded, bordered container that groups related rows. Ink splashes need a
  // Material ancestor, so the card itself is one, clipped to its shape.
  Widget _card({required List<Widget> children}) => Material(
        color: Palette.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Palette.border),
        ),
        child: Column(children: children),
      );

  // A tappable settings row. [color] tints destructive actions (sign out,
  // delete); otherwise the row reads in the app's neutral ink.
  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) =>
      ListTile(
        leading: Icon(icon, size: 22, color: color ?? Palette.inkSoft),
        title: Text(
          title,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(color: color),
        ),
        trailing: Icon(Icons.chevron_right, size: 20, color: Palette.inkFaint),
        onTap: onTap,
      );

  Future<void> _confirmSignOut(BuildContext context) async {
    final l = AppLocalizations.of(context);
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
      context.showErrorSnackBar(localizedError(AppLocalizations.of(context), e));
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
