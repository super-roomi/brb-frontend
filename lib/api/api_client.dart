import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../state/app_lang.dart';

class ApiException implements Exception {
  final int status;
  final String code;
  final String message;

  const ApiException(this.status, this.code, this.message);

  @override
  String toString() => message;
}

/// The one server error code the UI branches on (booking flow reloads slots
/// when the chosen time was taken between availability and commit). Shared so
/// the branch and the localized-message lookup can't drift from the string the
/// backend throws.
const String errCodeSlotTaken = 'SLOT_TAKEN';

/// Thin JSON client: bearer auth, one transparent refresh-and-retry on 401,
/// tokens in the platform keychain/keystore.
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  // first_unlock keeps the Keychain item readable after first device unlock and
  // avoids the entitlement-strict default that throws on the iOS simulator.
  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  static const _kAccess = 'access_token';
  static const _kRefresh = 'refresh_token';

  String? _accessToken;
  String? _refreshToken;

  // One reused client: a fresh http.Client per request means a new TLS
  // handshake every time and sockets leaked until GC.
  final http.Client _httpClient = http.Client();

  // The in-flight token refresh, shared by every request that hits a 401 at the
  // same time (single-flight). Without this, a screen firing three requests in
  // parallel would spend the single-use refresh token three times — two of
  // those fail and log the user out at random.
  Future<bool>? _refreshing;

  // Cap per request so a stalled connection surfaces an error instead of
  // spinning in the UI forever.
  static const _timeout = Duration(seconds: 15);

  /// Set by AuthController; called when the session is unrecoverable.
  void Function()? onSessionExpired;

  Future<void> loadTokens() async {
    try {
      _accessToken = await _storage.read(key: _kAccess);
      _refreshToken = await _storage.read(key: _kRefresh);
    } catch (_) {
      // Keychain unreadable (e.g. iOS simulator): start with no session.
      _accessToken = null;
      _refreshToken = null;
    }
  }

  bool get hasSession => _refreshToken != null;

  String? get refreshToken => _refreshToken;

  Future<void> saveTokens({required String access, required String refresh}) async {
    // Hold tokens in memory first so login always succeeds even if the platform
    // secure store rejects the write (the session then lasts until app exit).
    _accessToken = access;
    _refreshToken = refresh;
    try {
      await _storage.write(key: _kAccess, value: access);
      await _storage.write(key: _kRefresh, value: refresh);
    } catch (_) {
      // Persist failed — memory copy keeps the current session working.
    }
  }

  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
    try {
      await _storage.delete(key: _kAccess);
      await _storage.delete(key: _kRefresh);
    } catch (_) {}
  }

  Future<Map<String, dynamic>> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<Map<String, dynamic>> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  Future<Map<String, dynamic>> put(String path, {Object? body}) =>
      _send('PUT', path, body: body);

  Future<Map<String, dynamic>> patch(String path, {Object? body}) =>
      _send('PATCH', path, body: body);

  Future<Map<String, dynamic>> delete(String path, {Object? body}) =>
      _send('DELETE', path, body: body);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    bool retried = false,
  }) async {
    // Send the current content language on every request so the backend
    // returns localized shop/service/barber names (?lang=en|ar|ckb).
    final q = <String, String>{...?query, 'lang': appLang};
    final uri = Uri.parse('$apiBaseUrl$path').replace(queryParameters: q);
    final request = http.Request(method, uri);
    request.headers['Content-Type'] = 'application/json';
    if (_accessToken != null) {
      request.headers['Authorization'] = 'Bearer $_accessToken';
    }
    if (body != null) request.body = jsonEncode(body);

    final streamed = await _httpClient.send(request).timeout(_timeout);
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 401 && !retried && _refreshToken != null) {
      final refreshed = await _tryRefresh();
      if (refreshed) {
        return _send(method, path, query: query, body: body, retried: true);
      }
      await clearTokens();
      onSessionExpired?.call();
    }

    final Map<String, dynamic> data;
    try {
      data = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException {
      // The body wasn't JSON — almost always because the API base URL points at
      // the wrong host (a landing/error page served as HTML), not the backend.
      // Surface that plainly, naming the host we actually reached, instead of a
      // raw "Unexpected character <!DOCTYPE html>" FormatException.
      throw ApiException(
        response.statusCode,
        'NOT_JSON',
        'Server at ${uri.host} returned a non-JSON response '
            '(HTTP ${response.statusCode}). Check the API base URL.',
      );
    }

    if (response.statusCode >= 400) {
      final err = data['error'] as Map<String, dynamic>?;
      throw ApiException(
        response.statusCode,
        err?['code'] as String? ?? 'UNKNOWN',
        err?['message'] as String? ?? 'Something went wrong',
      );
    }
    return data;
  }

  // Single-flight: concurrent callers share one refresh Future, so the
  // single-use refresh token is exchanged exactly once. Cleared on completion
  // so the next expiry triggers a fresh refresh.
  Future<bool> _tryRefresh() {
    return _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);
  }

  Future<bool> _doRefresh() async {
    try {
      final res = await _httpClient
          .post(
            Uri.parse('$apiBaseUrl/auth/refresh'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'refreshToken': _refreshToken}),
          )
          .timeout(_timeout);
      if (res.statusCode != 200) return false;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      await saveTokens(
        access: data['accessToken'] as String,
        refresh: data['refreshToken'] as String,
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
