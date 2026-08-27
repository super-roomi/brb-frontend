import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// One-time "has this person seen the tour" flags.
///
/// Stored per install in the same secure store the session tokens use, so no
/// extra dependency. Customers and barbers have separate keys: a barber is also
/// a customer account, and the two tours cover different screens, so seeing one
/// must not suppress the other.
///
/// The keys are versioned. Bumping `_v1` to `_v2` re-shows the tour to everyone
/// after a release big enough to be worth re-introducing — cheaper and clearer
/// than a migration.
class OnboardingFlags {
  OnboardingFlags._();
  static final OnboardingFlags instance = OnboardingFlags._();

  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const customerKey = 'onboarding_customer_v1';
  static const barberKey = 'onboarding_barber_v1';

  /// True when the tour still needs showing.
  ///
  /// A storage failure returns false ("already seen"). Failing closed matters:
  /// if the keychain is unreadable, returning true would re-show the tour on
  /// every single launch, which is far worse than never showing it.
  Future<bool> shouldShow(String key) async {
    try {
      return await _storage.read(key: key) == null;
    } catch (_) {
      return false;
    }
  }

  Future<void> markSeen(String key) async {
    try {
      await _storage.write(key: key, value: 'seen');
    } catch (_) {
      // Unwritable store: the tour shows again next launch. Acceptable — the
      // alternative is failing the user's dismissal outright.
    }
  }

  /// Backs "replay the tour" in Profile.
  Future<void> reset(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (_) {}
  }
}
