import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../api/repository.dart';
import '../firebase_options.dart';
import '../state/refresh.dart';

/// Background / terminated-state message handler. Must be a top-level function
/// annotated so it survives tree-shaking. Notification-type messages are shown
/// by the OS automatically; this exists so data-only messages don't crash.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {}

/// Owns FCM: initializes Firebase, requests permission, and keeps the backend's
/// device-token record in sync. Resilient to Firebase not being configured yet
/// (no google-services.json) — everything becomes a no-op instead of crashing.
class PushService {
  PushService._();
  static final PushService instance = PushService._();

  bool _available = false;
  bool _started = false;
  String? _token;

  // Single-flight init: main() fires this without awaiting so the first frame
  // isn't blocked on Firebase; start()/stop() await it before touching FCM.
  Future<void>? _initFuture;

  FirebaseMessaging get _fm => FirebaseMessaging.instance;

  /// Call once at app start (before login). Safe to call without Firebase
  /// config, and safe to call without awaiting — later calls join the same run.
  Future<void> init() => _initFuture ??= _doInit();

  Future<void> _doInit() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
      // iOS suppresses notification banners while the app is foregrounded
      // unless we opt in; without this, foreground pushes are silent on iOS.
      await _fm.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
      // Foreground push handling. Two audiences:
      //  * Customers: booking updates (accept / decline / reminder) light the
      //    golden dot on the Bookings tab so the change is visible without
      //    opening it.
      //  * Barbers: a NEW_RESERVATION ping refreshes the requests queue so a new
      //    request appears immediately, with no pull-to-refresh.
      FirebaseMessaging.onMessage.listen((m) {
        debugPrint('FCM foreground: ${m.notification?.title}');
        final type = m.data['type'];
        const bookingUpdates = {
          'BOOKING_ACCEPTED',
          'BOOKING_DECLINED',
          'BOOKING_REMINDER',
        };
        if (bookingUpdates.contains(type)) {
          showBookingsBadge();
        }
        if (type == 'NEW_RESERVATION') {
          notifyBarberRequestsChanged();
        }
      });
      _fm.onTokenRefresh.listen((t) {
        _token = t;
        if (_started) _register(t);
      });
      _available = true;
    } catch (e) {
      // No google-services.json / Firebase not set up: push stays inactive.
      debugPrint('Firebase not configured — push disabled: $e');
      _available = false;
    }
  }

  /// Call after the user signs in: request permission, fetch + register token.
  Future<void> start() async {
    await init(); // no-op if already initialized; joins the in-flight init
    if (!_available) return;
    _started = true;
    try {
      await _fm.requestPermission(); // iOS + Android 13+ runtime prompt.
      // On iOS the FCM token isn't available until APNs has delivered its token
      // (the AppDelegate triggers registration at launch). Calling getToken()
      // before then throws apns-token-not-set, so wait for the APNs token first
      // (best-effort; give up after ~15s and let onTokenRefresh register it if
      // it arrives later).
      if (!kIsWeb && Platform.isIOS) {
        for (var i = 0; i < 15 && (await _fm.getAPNSToken()) == null; i++) {
          await Future<void>.delayed(const Duration(seconds: 1));
        }
      }
      final token = await _fm.getToken();
      if (token != null) {
        _token = token;
        await _register(token);
      }
    } catch (e) {
      debugPrint('PushService.start failed: $e');
    }
  }

  /// Call on logout: unregister this device so it stops receiving pushes.
  /// Must run before tokens are cleared (the endpoint needs auth).
  Future<void> stop() async {
    _started = false;
    await init();
    if (!_available) return;
    final token = _token;
    if (token != null) {
      try {
        await Repository.instance.unregisterDevice(token);
      } catch (_) {}
    }
    _token = null;
  }

  Future<void> _register(String token) async {
    try {
      final platform = !kIsWeb && Platform.isIOS ? 'ios' : 'android';
      await Repository.instance.registerDevice(token, platform);
      debugPrint('FCM device token registered ($platform)');
    } catch (e) {
      debugPrint('device token register failed: $e');
    }
  }
}
