import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/api_client.dart';
import '../l10n/app_localizations.dart';
import '../l10n_helpers.dart';
import '../state/auth_controller.dart';

/// First-login name screen. The display name is chosen exactly once here and
/// then locked server-side — there is no rename. AuthGate shows this whenever a
/// signed-in user has `nameChosen == false`; a successful set flips the flag
/// and advances the gate to the app.
class NameEntryScreen extends StatefulWidget {
  const NameEntryScreen({super.key});

  @override
  State<NameEntryScreen> createState() => _NameEntryScreenState();
}

class _NameEntryScreenState extends State<NameEntryScreen> {
  final _controller = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _valid => _controller.text.trim().length >= 2;

  Future<void> _submit() async {
    final name = _controller.text.trim();
    if (name.length < 2) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      // On success nameChosen flips true, so AuthGate rebuilds into the app.
      await context.read<AuthController>().setName(name);
    } on ApiException catch (e) {
      // Includes the moderation rejection (NAME_REJECTED) and the already-set
      // conflict — surface the server's message either way.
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
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.nameScreenTitle, style: text.headlineSmall),
                const SizedBox(height: 12),
                Text(l.nameScreenBody, style: text.bodyMedium),
                const SizedBox(height: 24),
                TextField(
                  controller: _controller,
                  autofocus: true,
                  enabled: !_busy,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  maxLength: 60,
                  decoration: InputDecoration(
                    labelText: l.yourName,
                    errorText: _error,
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _busy || !_valid ? null : _submit,
                  child: _busy
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l.nameContinue),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
