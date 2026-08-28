import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../screens/login_screen.dart';
import '../state/auth_controller.dart';
import '../theme.dart';

/// The auth wall a guest hits. Browsing is open — the catalogue endpoints are
/// public — so signing in is only asked for at the moment it's actually needed:
/// booking, reviewing, or opening a personal tab.
///
/// Returns true when the caller may proceed: either the user was already signed
/// in, or they signed in just now. Returns false if they backed out.
///
/// The login screen is pushed onto the root navigator rather than swapping the
/// tree, so the guest keeps their place — after signing in they land back on
/// the shop they were looking at and can carry straight on.
Future<bool> ensureSignedIn(BuildContext context) async {
  final auth = context.read<AuthController>();
  if (!auth.isGuest) return true;

  await Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute(builder: (_) => const LoginScreen()),
  );
  if (!context.mounted) return false;
  return context.read<AuthController>().status == AuthStatus.signedIn;
}

/// Open a route that needs an account, asking a guest to sign in first and
/// abandoning the navigation if they decline. Keeps the gate a one-liner at
/// each call site instead of repeating the await/mounted dance.
Future<void> pushGated(BuildContext context, WidgetBuilder builder) async {
  if (!await ensureSignedIn(context)) return;
  if (!context.mounted) return;
  await Navigator.of(context).push(MaterialPageRoute(builder: builder));
}

/// Stand-in for a tab a guest can't use yet (Bookings, Profile). Explains what
/// signing in unlocks and offers the same gate, rather than showing an empty or
/// broken list.
class SignInPrompt extends StatelessWidget {
  const SignInPrompt({super.key, required this.message});

  /// What this particular tab needs an account for.
  final String message;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 40, color: Palette.inkFaint),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center, style: text.titleMedium),
            const SizedBox(height: 8),
            Text(
              l.signInRequiredBody,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: Palette.inkSoft),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => ensureSignedIn(context),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: 24),
              ),
              child: Text(l.signInAction),
            ),
          ],
        ),
      ),
    );
  }
}
