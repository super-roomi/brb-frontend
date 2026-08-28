import 'package:flutter/cupertino.dart' show CupertinoLocalizations;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'l10n_helpers.dart';
import 'screens/barber_dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'screens/name_entry_screen.dart';
import 'screens/shell.dart';
import 'services/push_service.dart';
import 'state/auth_controller.dart';
import 'state/home_greeting.dart';
import 'state/locale_controller.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Decoded images are resized to their display size (see ShopImage), so a
  // smaller in-memory image cache is plenty; keeps peak memory predictable.
  PaintingBinding.instance.imageCache.maximumSizeBytes = 64 << 20; // 64 MB
  // Pick this launch's home greeting before the first frame so it's fixed for
  // the whole session. Bounded so a slow secure-storage read can't stall boot.
  await initHomeGreeting().timeout(const Duration(seconds: 2), onTimeout: () {});
  // Kick off Firebase/FCM init without blocking the first frame — the app
  // draws immediately and PushService.start() awaits this before using FCM.
  PushService.instance.init();
  runApp(const BarberApp());
}

class BarberApp extends StatelessWidget {
  const BarberApp({super.key});

  // Built once: buildTheme() constructs a full GoogleFonts text theme, so it
  // shouldn't run again on every locale change.
  static final ThemeData _theme = buildTheme();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => LocaleController()),
      ],
      child: Consumer<LocaleController>(
        builder: (context, localeController, _) => MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context).appName,
          debugShowCheckedModeBanner: false,
          theme: _theme,
          locale: localeController.locale,
          supportedLocales: const [Locale('en'), Locale('ar'), Locale('ckb')],
          // Point intl's date/number formatting at a locale it actually has
          // data for (ckb → ar), so DateFormat/NumberFormat never throw.
          localeResolutionCallback: (deviceLocale, supported) {
            final resolved = supported.firstWhere(
              (l) => l.languageCode == deviceLocale?.languageCode,
              orElse: () => const Locale('en'),
            );
            Intl.defaultLocale = intlLocale(resolved.languageCode);
            return resolved;
          },
          localizationsDelegates: const [
            AppLocalizations.delegate,
            // Kurdish (ckb) has no built-in Material/Cupertino/Widgets data, so
            // borrow Arabic's — both are RTL and visually consistent.
            _CkbFallbackDelegate<MaterialLocalizations>(
              GlobalMaterialLocalizations.delegate,
            ),
            _CkbFallbackDelegate<CupertinoLocalizations>(
              GlobalCupertinoLocalizations.delegate,
            ),
            _CkbFallbackDelegate<WidgetsLocalizations>(
              GlobalWidgetsLocalizations.delegate,
            ),
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          home: const AuthGate(),
        ),
      ),
    );
  }
}

/// Serves the Arabic localization data for the `ckb` locale. Only claims to
/// support `ckb`; every other locale falls through to the real global delegate.
class _CkbFallbackDelegate<T> extends LocalizationsDelegate<T> {
  final LocalizationsDelegate<T> _inner;
  const _CkbFallbackDelegate(this._inner);

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ckb';

  @override
  Future<T> load(Locale locale) => _inner.load(const Locale('ar'));

  @override
  bool shouldReload(covariant LocalizationsDelegate<T> old) => false;
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // Listen to just the fields that pick the root screen. nameChosen is one of
    // them: a first-login user sets their name once, and flipping the flag
    // advances the gate from the name screen into the app.
    final (status, isBarber, nameChosen, isGuest) =
        context.select<AuthController, (AuthStatus, bool, bool, bool)>(
      (a) => (a.status, a.isBarber, a.user?.nameChosen ?? true, a.isGuest),
    );
    return switch (status) {
      AuthStatus.restoring => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      // Guests browse the same Shell as signed-in customers — the catalogue is
      // public. Rendering the identical widget here means signing in later
      // preserves the Shell's state instead of rebuilding the app under them.
      AuthStatus.signedOut when isGuest => const Shell(),
      AuthStatus.signedOut => const LoginScreen(),
      // First login: choose a display name once before entering the app.
      AuthStatus.signedIn when !nameChosen => const NameEntryScreen(),
      // Barbers land on their dashboard (Requests first); customers on the app.
      AuthStatus.signedIn =>
        isBarber ? const BarberDashboardScreen(asHome: true) : const Shell(),
    };
  }
}
