import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// Deployed backend. Override at build/run time with:
///   flutter run --dart-define=API_BASE=https://your-host/api
const _prodApiBase = 'https://brb-backend-pqwo.onrender.com/api';

/// Set to true to hit a locally-running backend instead of production.
const _useLocalBackend =
    bool.fromEnvironment('USE_LOCAL_BACKEND', defaultValue: false);

/// Google OAuth WEB client id — the backend verifies ID tokens against it, so
/// this must match the server's GOOGLE_CLIENT_ID. PLACEHOLDER until real
/// Google Cloud Console credentials exist; Google sign-in fails against it,
/// so use the test-login button during development. Override without editing:
///   flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=xxx.apps.googleusercontent.com
const googleServerClientId = String.fromEnvironment(
  'GOOGLE_SERVER_CLIENT_ID',
  defaultValue: 'YOUR_WEB_CLIENT_ID.apps.googleusercontent.com',
);

/// Shows the developer test-login button on the login screen. Always on in
/// debug/profile builds; off in release unless forced with
///   --dart-define=SHOW_TEST_LOGIN=true
/// (the backend additionally refuses test-login in production).
bool get showTestLogin =>
    kReleaseMode ? const bool.fromEnvironment('SHOW_TEST_LOGIN') : true;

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
