import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// Deployed backend. Override at build/run time with:
///   flutter run --dart-define=API_BASE=https://your-host/api
const _prodApiBase = 'https://brb-backend-pqwo.onrender.com/api';

/// Set to true to hit a locally-running backend instead of production.
const _useLocalBackend =
    bool.fromEnvironment('USE_LOCAL_BACKEND', defaultValue: false);

/// Public marketing/legal site. The in-app Privacy Policy and Terms links open
/// these (App Store guideline 5.1.1 requires the privacy policy to be reachable
/// from within the app). Netlify serves /privacy and /terms — both verified
/// reachable (HTTP 200) on 2026-07-26. If a custom domain is ever put in front
/// of this, change it here and re-verify both paths before shipping a build:
/// an unreachable privacy policy is an App Store rejection.
const websiteBase = 'https://maqast.netlify.app';
const privacyPolicyUrl = '$websiteBase/privacy';
const termsUrl = '$websiteBase/terms';

/// Google OAuth WEB client id — the backend verifies ID tokens against it, so
/// this must match the server's GOOGLE_CLIENT_ID. This is the maqast-31549
/// project's web client (client_type 3 in google-services.json); it's a public
/// identifier, not a secret. Still overridable for other environments:
///   flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=xxx.apps.googleusercontent.com
const googleServerClientId = String.fromEnvironment(
  'GOOGLE_SERVER_CLIENT_ID',
  defaultValue: '179315691110-96pe91aoljihtm443gagkpr8u5vtfkmd.apps.googleusercontent.com',
);

/// Shows the developer test-login button on the login screen.
///
/// Debug/profile builds only — there is deliberately no way to force it on in
/// a release build. The endpoint it calls signs in as any email with no
/// credential, and the backend now registers it only when NODE_ENV is not
/// "production", so in a release build pointed at production the button could
/// never work anyway. Removing the override keeps the two sides honest.
bool get showTestLogin => !kReleaseMode;

/// Base URL for all API calls.
String get apiBaseUrl {
  const override = String.fromEnvironment('API_BASE');
  if (override.isNotEmpty) return override;
  if (_useLocalBackend) {
    // Local dev: Android emulator reaches the host via 10.0.2.2; iOS simulator
    // and desktop use localhost. Physical devices need the machine's LAN IP.
    if (!kIsWeb && Platform.isAndroid) return 'http://10.0.2.2:4000/api';
    return 'http://localhost:4000/api';
  }
  return _prodApiBase;
}
