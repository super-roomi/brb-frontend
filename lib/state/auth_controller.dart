import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../api/models.dart';
import '../api/repository.dart';
import '../services/push_service.dart';

enum AuthStatus { restoring, signedOut, signedIn }

class AuthController extends ChangeNotifier {
  final Repository _repo = Repository.instance;

  AuthStatus status = AuthStatus.restoring;
  UserProfile? user;
  // Non-null when the signed-in phone also belongs to a barber.
  BarberProfile? barber;
  bool get isBarber => barber != null;

  // The user chose to look around without an account. Browsing the catalogue is
  // public on the server too (shop list, search, shop detail, nearby), so a
  // guest sees real content; anything that writes or is personal — booking,
  // reviewing, the Bookings and Profile tabs — asks them to sign in first.
  bool _browsing = false;
  bool get isGuest => status == AuthStatus.signedOut && _browsing;

  void browseAsGuest() {
    _browsing = true;
    notifyListeners();
  }

  AuthController() {
    ApiClient.instance.onSessionExpired = _handleSessionExpired;
    _restore();
  }

  Future<void> _refreshBarber() async {
    try {
      barber = await _repo.barberMe();
    } catch (_) {
      barber = null;
    }
    notifyListeners();
  }

  Future<void> _restore() async {
    try {
      await ApiClient.instance.loadTokens();
    } catch (_) {
      // Secure storage unavailable (fresh simulator, missing entitlement):
      // treat as signed out rather than hanging on the splash spinner.
      status = AuthStatus.signedOut;
      notifyListeners();
      return;
    }
    if (!ApiClient.instance.hasSession) {
      status = AuthStatus.signedOut;
      notifyListeners();
      return;
    }
    try {
      user = await _repo.me();
      status = AuthStatus.signedIn;
      PushService.instance.start();
      await _refreshBarber();
    } on ApiException {
      status = AuthStatus.signedOut;
    } catch (_) {
      // Offline with stored tokens: let the user in; API calls surface errors.
      status = ApiClient.instance.hasSession ? AuthStatus.signedIn : AuthStatus.signedOut;
    }
    notifyListeners();
  }

  void signedIn(UserProfile profile) {
    user = profile;
    _browsing = false;
    status = AuthStatus.signedIn;
    notifyListeners();
    PushService.instance.start();
    _refreshBarber();
  }

  /// One-time display-name set on the first-login name screen. The server
  /// moderates the name and refuses a second set; on success `nameChosen`
  /// flips true, which advances AuthGate out of the name screen.
  Future<void> setName(String name) async {
    user = await _repo.setName(name);
    notifyListeners();
  }

  Future<void> signOut() async {
    // Unregister the device first — the endpoint needs the session that logout
    // is about to clear.
    await PushService.instance.stop();
    await _repo.logout();
    user = null;
    barber = null;
    // Signing out is deliberate, so land on the login screen rather than
    // silently dropping the user into guest browsing.
    _browsing = false;
    status = AuthStatus.signedOut;
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    // Unregister the device while still authenticated (the server also cascades
    // the token on delete, but this cleans up local push state), then delete
    // the account and drop to the signed-out state.
    await PushService.instance.stop();
    await _repo.deleteAccount();
    user = null;
    barber = null;
    _browsing = false;
    status = AuthStatus.signedOut;
    notifyListeners();
  }

  void _handleSessionExpired() {
    user = null;
    barber = null;
    status = AuthStatus.signedOut;
    notifyListeners();
  }
}
