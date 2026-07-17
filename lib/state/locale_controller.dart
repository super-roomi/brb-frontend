import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'app_lang.dart';

/// Holds the app's chosen locale (null = follow the device), persisted so the
/// choice survives restarts.
class LocaleController extends ChangeNotifier {
  static const _key = 'app_locale';
  static const _storage = FlutterSecureStorage();

  Locale? _locale;
  Locale? get locale => _locale;

  LocaleController() {
    _load();
  }

  Future<void> _load() async {
    try {
      final code = await _storage.read(key: _key);
      if (code != null && code.isNotEmpty) {
        _locale = Locale(code);
        setAppLang(code);
        notifyListeners();
      }
    } catch (_) {
      // Secure storage unavailable — fall back to the device locale.
    }
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    setAppLang(locale.languageCode);
    notifyListeners();
    try {
      await _storage.write(key: _key, value: locale.languageCode);
    } catch (_) {}
  }
}
