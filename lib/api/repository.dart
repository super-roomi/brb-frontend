import '../state/app_lang.dart';
import 'api_client.dart';
import 'models.dart';

/// All server calls used by the app, typed.
class Repository {
  Repository._();
  static final Repository instance = Repository._();

  final ApiClient _api = ApiClient.instance;

  // Parse a JSON array under [raw] into a typed list. Every list endpoint has
  // the same shape: cast to List, map each element through the model's
  // fromJson, collect. Kept in one place so the cast and null-behaviour stay
  // identical across all of them.
  static List<T> _list<T>(
    dynamic raw,
    T Function(Map<String, dynamic>) fromJson,
  ) =>
      (raw as List).map((e) => fromJson(e as Map<String, dynamic>)).toList();

  // ---- Auth ----

  /// Exchanges a Google ID token (from google_sign_in) for a session.
  Future<({UserProfile user, bool isNewUser})> loginWithGoogle(
      String idToken) async {
    final data = await _api.post('/auth/google', body: {'idToken': idToken});
    return _sessionFrom(data);
  }

  /// Exchanges an Apple identity token (from sign_in_with_apple) for a session.
  /// [fullName] is only available on the very first authorization — Apple never
  /// sends it again — so we forward it once and let the backend persist it.
  Future<({UserProfile user, bool isNewUser})> loginWithApple(
      String identityToken, {String? fullName}) async {
    final data = await _api.post('/auth/apple', body: {
      'identityToken': identityToken,
      'fullName': ?fullName,
    });
    return _sessionFrom(data);
  }

  /// Developer login without Google — the backend only allows this outside
  /// production. Backs the test-login button on the login screen.
  Future<({UserProfile user, bool isNewUser})> testLogin() async {
    final data = await _api.post('/auth/test-login', body: const {});
    return _sessionFrom(data);
  }

  Future<({UserProfile user, bool isNewUser})> _sessionFrom(
      Map<String, dynamic> data) async {
    await _api.saveTokens(
      access: data['accessToken'] as String,
      refresh: data['refreshToken'] as String,
    );
    return (
      user: UserProfile.fromJson(data['user'] as Map<String, dynamic>),
      isNewUser: data['isNewUser'] as bool,
    );
  }

  Future<UserProfile> me() async {
    final data = await _api.get('/auth/me');
    return UserProfile.fromJson(data['user'] as Map<String, dynamic>);
  }

  /// Permanently deletes the signed-in user's account and all their data,
  /// then clears the local session. Backs the in-app "Delete account" action.
  Future<void> deleteAccount() async {
    await _api.delete('/auth/me');
    await _api.clearTokens();
  }

  /// One-time display-name set (first-login name screen). The server moderates
  /// the name and rejects a second set; the caller surfaces the error.
  Future<UserProfile> setName(String name) async {
    final data = await _api.patch('/auth/me', body: {'name': name});
    return UserProfile.fromJson(data['user'] as Map<String, dynamic>);
  }

  // ---- Catalog ----

  // Cities are static reference data — cache them for the session so revisits
  // don't refetch. Keyed by content language since names come back localized.
  List<City>? _citiesCache;
  String? _citiesCacheLang;

  Future<List<City>> cities() async {
    final cached = _citiesCache;
    if (cached != null && _citiesCacheLang == appLang) return cached;
    final lang = appLang;
    final data = await _api.get('/cities');
    final list = _list(data['cities'], City.fromJson);
    _citiesCache = list;
    _citiesCacheLang = lang;
    return list;
  }

  Future<List<ShopSummary>> shops({String? cityId, String? search, int? pageSize}) async {
    final data = await _api.get('/shops', query: {
      'cityId': ?cityId,
      if (search != null && search.isNotEmpty) 'search': search,
      // Quick booking scans a wider page to find the nearest shops.
      if (pageSize != null) 'pageSize': '$pageSize',
    });
    return _list(data['shops'], ShopSummary.fromJson);
  }

  /// Live shops within [radiusKm] of a point, nearest first, with the distance
  /// measured server-side.
  ///
  /// Quick booking used to fetch a page of shops and measure distance on the
  /// device. That silently stops being correct once more than a page of shops
  /// is live — the "nearest" ones would only be the nearest of whichever page
  /// tier and rating happened to return — and it downloaded the whole list on
  /// every open.
  Future<List<ShopSummary>> nearbyShops({
    required double lat,
    required double lng,
    double radiusKm = 3,
    int limit = 3,
  }) async {
    final data = await _api.get('/shops/nearby', query: {
      'lat': '$lat',
      'lng': '$lng',
      'radiusKm': '$radiusKm',
      'limit': '$limit',
    });
    return _list(data['shops'], ShopSummary.fromJson);
  }

  /// Up to 3 curated "Barber of the Week" shops, shown atop the home list.
  Future<List<ShopSummary>> shopsOfTheWeek() async {
    final data = await _api.get('/shops/of-the-week');
    return _list(data['shops'], ShopSummary.fromJson);
  }

  Future<ShopDetail> shop(String id) async {
    final data = await _api.get('/shops/$id');
    return ShopDetail.fromJson(data['shop'] as Map<String, dynamic>);
  }

  Future<List<Review>> reviews(String shopId) async {
    final data = await _api.get('/shops/$shopId/reviews');
    return _list(data['reviews'], Review.fromJson);
  }

  Future<List<Slot>> availability({
    required String shopId,
    required String serviceId,
    required String date,
    String? barberId,
  }) async {
    final data = await _api.get(
      '/shops/$shopId/availability',
      query: {
        'date': date,
        'serviceId': serviceId,
        'barberId': ?barberId,
      },
    );
    return _list(data['slots'], Slot.fromJson);
  }

  // ---- Reservations ----

  Future<Reservation> createReservation({
    required String shopId,
    required String serviceId,
    required String date,
    required int startMinute,
    String? barberId,
  }) async {
    final data = await _api.post('/reservations', body: {
      'shopId': shopId,
      'serviceId': serviceId,
      'date': date,
      'startMinute': startMinute,
      'barberId': ?barberId,
    });
    return Reservation.fromJson(data['reservation'] as Map<String, dynamic>);
  }

  // ---- Book for two (double booking) ----
  //
  // One person books two back-to-back cuts, their own and a friend's, both
  // discounted. This is the same-visit bring-a-friend flow: because both cuts
  // are committed up front, the discount is settled at booking time.

  /// Free start times for a double of the two chosen services on [date].
  Future<List<Slot>> doubleAvailability({
    required String shopId,
    required String date,
    required String firstServiceId,
    required String secondServiceId,
  }) async {
    final data = await _api.get('/shops/$shopId/double-availability', query: {
      'date': date,
      'firstServiceId': firstServiceId,
      'secondServiceId': secondServiceId,
    });
    return _list(data['slots'], Slot.fromJson);
  }

  /// Book both cuts at once. Returns the two reservations.
  Future<List<Reservation>> createDoubleBooking({
    required String shopId,
    required String date,
    required int startMinute,
    required String firstServiceId,
    required String secondServiceId,
    String? guestName,
    String? barberId,
  }) async {
    final data = await _api.post('/reservations/double', body: {
      'shopId': shopId,
      'date': date,
      'startMinute': startMinute,
      'firstServiceId': firstServiceId,
      'secondServiceId': secondServiceId,
      'guestName': ?guestName,
      'barberId': ?barberId,
    });
    return _list(data['reservations'], Reservation.fromJson);
  }

  Future<List<Reservation>> myReservations(String scope) async {
    final data = await _api.get('/reservations/mine', query: {'scope': scope});
    return _list(data['reservations'], Reservation.fromJson);
  }

  Future<Reservation> cancelReservation(String id) async {
    final data = await _api.post('/reservations/$id/cancel');
    return Reservation.fromJson(data['reservation'] as Map<String, dynamic>);
  }

  // ---- Reviews ----

  Future<void> submitReview({
    required String shopId,
    required int rating,
    required String comment,
  }) async {
    await _api.put('/shops/$shopId/review', body: {'rating': rating, 'comment': comment});
  }

  // ---- Barber self-service ----

  /// Returns the barber profile if the logged-in user's phone is a barber,
  /// else null.
  Future<BarberProfile?> barberMe() async {
    final data = await _api.get('/barber/me');
    if (data['isBarber'] != true) return null;
    return BarberProfile.fromJson(data['barber'] as Map<String, dynamic>);
  }

  Future<BarberStats> barberStats() async {
    final data = await _api.get('/barber/stats');
    return BarberStats.fromJson(data);
  }

  Future<List<TodayAppointment>> barberToday() async {
    final data = await _api.get('/barber/today');
    final offset = data['utcOffsetMinutes'] as int? ?? 180;
    return _list(data['appointments'], (m) => TodayAppointment.fromJson(m, offset));
  }

  Future<({bool autoApprove, int approved})> setAutoApprove(bool enabled) async {
    final data = await _api.patch('/barber/auto-approve', body: {'enabled': enabled});
    return (
      autoApprove: data['autoApprove'] as bool,
      approved: data['approved'] as int? ?? 0,
    );
  }

  Future<List<BarberRequest>> barberRequests() async {
    final data = await _api.get('/barber/requests');
    return _list(data['requests'], BarberRequest.fromJson);
  }

  Future<List<BarberCustomer>> barberCustomers() async {
    final data = await _api.get('/barber/customers');
    return _list(data['customers'], BarberCustomer.fromJson);
  }

  Future<void> decideRequest(String reservationId, bool accept) async {
    await _api.post('/barber/reservations/$reservationId/${accept ? 'accept' : 'decline'}');
  }

  // ---- Notifications ----

  Future<({int unread, List<AppNotification> items})> notifications() async {
    final data = await _api.get('/notifications');
    return (
      unread: data['unread'] as int,
      items: _list(data['notifications'], AppNotification.fromJson),
    );
  }

  Future<void> markNotificationsRead() async {
    await _api.post('/notifications/read');
  }

  // ---- Push (FCM) device tokens ----

  Future<void> registerDevice(String token, String platform) async {
    await _api.post('/notifications/device', body: {'token': token, 'platform': platform});
  }

  Future<void> unregisterDevice(String token) async {
    await _api.post('/notifications/device/unregister', body: {'token': token});
  }

  Future<void> logout() async {
    // Best effort server-side revocation; local clear always happens.
    try {
      final token = _api.refreshToken;
      if (token != null) {
        await _api.post('/auth/logout', body: {'refreshToken': token});
      }
    } catch (_) {}
    await _api.clearTokens();
  }
}
