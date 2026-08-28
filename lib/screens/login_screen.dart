import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../api/api_client.dart';
import '../api/models.dart';
import '../api/repository.dart';
import '../config.dart';
import '../l10n/app_localizations.dart';
import '../l10n_helpers.dart';
import '../state/auth_controller.dart';
import '../theme.dart';
import '../widgets/language_picker.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _busy = false;
  String? _error;
  bool _googleInitialized = false;

  /// True when this screen was pushed as a gate over a guest's session (see
  /// ensureSignedIn) rather than being the app's root while signed out. It
  /// changes two things: signing in pops back to whatever the guest was doing,
  /// and "just looking" is hidden — they're already browsing.
  bool get _isGate => Navigator.of(context).canPop();

  void _completeSignIn(UserProfile profile) {
    context.read<AuthController>().signedIn(profile);
    // AuthGate renders Shell either way, so its state survives; popping simply
    // uncovers the page the guest was on before the gate appeared.
    if (_isGate) Navigator.of(context).pop();
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final signIn = GoogleSignIn.instance;
      if (!_googleInitialized) {
        // serverClientId is the WEB client id: it makes Google issue an ID
        // token with our backend as the audience.
        await signIn.initialize(serverClientId: googleServerClientId);
        _googleInitialized = true;
      }
      final account = await signIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const GoogleSignInException(code: GoogleSignInExceptionCode.unknownError);
      }
      final result = await Repository.instance.loginWithGoogle(idToken);
      if (!mounted) return;
      _completeSignIn(result.user);
    } on GoogleSignInException catch (e) {
      if (!mounted) return;
      // Backing out of the account picker isn't an error.
      if (e.code != GoogleSignInExceptionCode.canceled) {
        setState(() => _error = AppLocalizations.of(context).googleSignInFailed);
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = localizedError(AppLocalizations.of(context), e));
    } catch (_) {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context).serverUnreachable);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signInWithApple() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.fullName,
          AppleIDAuthorizationScopes.email,
        ],
      );
      final identityToken = credential.identityToken;
      if (identityToken == null) {
        throw const SignInWithAppleAuthorizationException(
          code: AuthorizationErrorCode.failed,
          message: 'Apple returned no identity token',
        );
      }
      // Apple only hands back the name on the first authorization; stitch the
      // parts into a single display name, or null if this isn't the first time.
      final parts = [credential.givenName, credential.familyName]
          .map((s) => s?.trim() ?? '')
          .where((s) => s.isNotEmpty);
      final fullName = parts.join(' ');
      final result = await Repository.instance.loginWithApple(
        identityToken,
        fullName: fullName.isEmpty ? null : fullName,
      );
      if (!mounted) return;
      _completeSignIn(result.user);
    } on SignInWithAppleAuthorizationException catch (e) {
      if (!mounted) return;
      // Backing out of the Apple sheet isn't an error.
      if (e.code != AuthorizationErrorCode.canceled) {
        setState(() => _error = AppLocalizations.of(context).appleSignInFailed);
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = localizedError(AppLocalizations.of(context), e));
    } catch (_) {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context).serverUnreachable);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _testLogin() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await Repository.instance.testLogin();
      if (!mounted) return;
      _completeSignIn(result.user);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = localizedError(AppLocalizations.of(context), e));
    } catch (_) {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context).serverUnreachable);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return Scaffold(
      // As a gate this sits over the guest's session, so it needs a visible way
      // out — without one, changing your mind depends on knowing the iOS
      // edge-swipe. As the root login screen there is nothing to go back to, so
      // no bar is shown at all.
      appBar: _isGate
          ? AppBar(
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              leading: IconButton(
                icon: const Icon(Icons.close),
                tooltip: l.actionCancel,
                onPressed: () => Navigator.of(context).pop(),
              ),
            )
          : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          children: [
            SizedBox(height: _isGate ? 16 : 72),
            Text(
              l.appName.toUpperCase(),
              textAlign: TextAlign.center,
              style: text.labelLarge?.copyWith(letterSpacing: 3, color: Palette.inkSoft),
            ),
            const SizedBox(height: 40),
            Text(l.loginTagline, style: text.displaySmall),
            const SizedBox(height: 12),
            Text(
              l.loginSubtitle,
              style: text.bodyLarge?.copyWith(color: Palette.inkSoft),
            ),
            const SizedBox(height: 32),
            // Language first, so the rest of the flow (and onboarding) is read
            // in the chosen language. The selection persists app-wide.
            Center(
              child: Text(
                l.language,
                style: text.labelSmall?.copyWith(color: Palette.inkFaint),
              ),
            ),
            const SizedBox(height: 10),
            const Center(child: LanguagePicker(alignment: WrapAlignment.center)),
            const SizedBox(height: 40),
            if (_error != null) ...[
              Text(_error!, style: text.bodyMedium?.copyWith(color: Palette.error)),
              const SizedBox(height: 16),
            ],
            FilledButton.icon(
              onPressed: _busy ? null : _signInWithGoogle,
              icon: Text(
                'G',
                style: text.titleMedium?.copyWith(
                  color: Palette.goldSoft,
                  fontWeight: FontWeight.w700,
                ),
              ),
              label: Text(_busy ? l.signingIn : l.continueWithGoogle),
            ),
            // Apple requires Sign in with Apple to be offered alongside other
            // third-party logins on iOS (App Store guideline 4.8). The official
            // widget keeps the button style/localization review-compliant.
            if (!kIsWeb && Platform.isIOS) ...[
              const SizedBox(height: 12),
              SignInWithAppleButton(
                onPressed: _busy ? () {} : _signInWithApple,
                height: 48,
                borderRadius: BorderRadius.circular(8),
                style: Theme.of(context).brightness == Brightness.dark
                    ? SignInWithAppleButtonStyle.white
                    : SignInWithAppleButtonStyle.black,
              ),
            ],
            if (showTestLogin) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _busy ? null : _testLogin,
                child: Text(l.testLoginButton),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              l.googleSignInHelp,
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
            // Let people see the shops before asking for an account. Hidden
            // when this screen is the gate — a guest is already browsing.
            if (!_isGate) ...[
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: _busy
                      ? null
                      : () => context.read<AuthController>().browseAsGuest(),
                  child: Text(l.browseWithoutAccount),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
