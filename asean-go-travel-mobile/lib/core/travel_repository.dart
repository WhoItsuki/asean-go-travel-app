import 'dart:math';

import 'api_client.dart';
import 'session_store.dart';

class TravelRepository {
  TravelRepository(this.api, this.sessions);

  final ApiClient api;
  final SessionStore sessions;

  /// A network failure preserves the token so reconnecting does not log out.
  Future<Json?> restoreSession() async {
    api.token = await sessions.readToken();
    if (api.token == null) return null;
    try {
      return (await api.request('GET', 'profile'))['data'] as Json;
    } on ApiException catch (error) {
      if (error.status == 401) await sessions.clearToken();
      rethrow;
    }
  }

  Future<Json> signIn(String email, String password) => _authenticate(
    'auth/login',
    {'email': email.trim(), 'password': password, 'device_name': 'Flutter app'},
  );

  Future<Json> register({
    required String name,
    required String email,
    required String password,
    required String confirmation,
    String language = 'en',
  }) => _authenticate('auth/register', {
    'name': name.trim(),
    'email': email.trim(),
    'password': password,
    'password_confirmation': confirmation,
    'preferred_language': language,
    'device_name': 'Flutter app',
  });

  Future<Json> _authenticate(String path, Json body) async {
    final data = (await api.request('POST', path, body: body))['data'] as Json;
    final token = data['token'] as String;
    // Persist before treating the session as ready for navigation.
    await sessions.saveToken(token);
    api.token = token;
    return data['user'] as Json;
  }

  Future<void> signOut() async {
    // A connection failure keeps the session available for a safe retry.
    try {
      await api.request('POST', 'auth/logout');
    } on ApiException catch (error) {
      if (error.status != 401) rethrow;
    }
    await sessions.clearToken();
    api.token = null;
  }

  Future<void> requestPasswordReset(String email) async {
    await api.request(
      'POST',
      'auth/forgot-password',
      body: {'email': email.trim()},
    );
  }

  Future<Json> updateProfile(Json values) async =>
      (await api.request('PATCH', 'profile', body: values))['data'] as Json;

  Future<List<Json>> destinations() async =>
      ((await api.request('GET', 'destinations'))['data'] as List).cast<Json>();

  Future<Json> generateTrip(Json input) async =>
      (await api.request(
            'POST',
            'trips',
            body: input,
            timeout: const Duration(seconds: 240),
          ))['data']
          as Json;

  Future<Json> trips({int page = 1}) => api.request('GET', 'trips?page=$page');

  Future<Json> trip(int id) async =>
      (await api.request('GET', 'trips/$id'))['data'] as Json;

  Future<Json> saveTrip(int id) async =>
      (await api.request('POST', 'trips/$id/save'))['data'] as Json;

  Future<Json> cancelTrip(int id) async =>
      (await api.request('POST', 'trips/$id/cancel'))['data'] as Json;

  Future<void> deleteTrip(int id) async {
    await api.request('DELETE', 'trips/$id');
  }

  /// Other flights and hotels for this plan, each with its new plan total.
  Future<Json> tripOptions(int id) async =>
      (await api.request('GET', 'trips/$id/options'))['data'] as Json;
  Future<Json> changeTripOption(int id, String kind, String optionCode) async =>
      (await api.request(
            'PATCH',
            'trips/$id/selection',
            body: {'kind': kind, 'option_code': optionCode},
          ))['data']
          as Json;
  Future<Json> quote(int tripId, String kind) async =>
      (await api.request(
            'POST',
            'trips/$tripId/booking-quotes',
            body: {'kind': kind},
          ))['data']
          as Json;

  /// Keep the SAME key and body for retries after any lost/ambiguous response.
  Future<Json> confirmBooking({
    required String quoteId,
    required Json guest,
    required String idempotencyKey,
    required bool testModeConfirmed,
  }) async =>
      (await api.request(
            'POST',
            'bookings',
            body: {
              'quote_id': quoteId,
              'test_mode_confirmed': testModeConfirmed,
              'guest': guest,
            },
            idempotencyKey: idempotencyKey,
          ))['data']
          as Json;

  Future<Json> bookings({int page = 1}) =>
      api.request('GET', 'bookings?page=$page');

  Future<Json> refreshBooking(String id) async =>
      (await api.request('POST', 'bookings/$id/refresh'))['data'] as Json;

  Future<Json> cancelBooking(String id) async =>
      (await api.request(
            'POST',
            'bookings/$id/cancel',
            body: {'test_mode_confirmed': true},
          ))['data']
          as Json;

  static String newIdempotencyKey() {
    final random = Random.secure();
    return 'mobile_${List.generate(24, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join()}';
  }
}
