import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';

import '../api/api_client.dart';
import '../api/repository.dart';
import '../config.dart';
import '../l10n/app_localizations.dart';
import '../state/auth_controller.dart';
import '../theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _busy = false;
  String? _error;
  bool _googleInitialized = false;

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
      context.read<AuthController>().signedIn(result.user);
    } on GoogleSignInException catch (e) {
      if (!mounted) return;
      // Backing out of the account picker isn't an error.
      if (e.code != GoogleSignInExceptionCode.canceled) {
        setState(() => _error = AppLocalizations.of(context).googleSignInFailed);
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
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
      context.read<AuthController>().signedIn(result.user);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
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
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          children: [
            const SizedBox(height: 72),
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
            const SizedBox(height: 48),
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
          ],
        ),
      ),
    );
  }
}
