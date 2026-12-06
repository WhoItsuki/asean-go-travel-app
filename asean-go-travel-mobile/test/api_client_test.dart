import 'dart:convert';

import 'package:asean_go_travel/core/api_client.dart';
import 'package:asean_go_travel/core/session_store.dart';
import 'package:asean_go_travel/core/travel_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class MemorySessions implements SessionStore {
  String? value;
  @override
  Future<String?> readToken() async => value;
  @override
  Future<void> saveToken(String token) async => value = token;
  @override
  Future<void> clearToken() async => value = null;
}

void main() {
  test(
    'explicit provider rejection is retryable without claiming a plan was saved',
    () async {
      final api = ApiClient(
        client: MockClient(
          (_) async => http.Response(
            '{"code":"provider_unavailable","message":"AI unavailable"}',
            503,
          ),
        ),
      );
      await expectLater(
        api.request('POST', 'trips'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.outcomeMayBeUnknown,
            'known rejection',
            false,
          ),
        ),
      );
    },
  );
  test(
    'sends mobile bearer tokens and handles an empty successful response',
    () async {
      final api = ApiClient(
        client: MockClient((request) async {
          expect(request.headers['Authorization'], 'Bearer user-token');
          expect(request.headers['Accept'], 'application/json');
          return http.Response('', 204);
        }),
      )..token = 'user-token';
      expect(await api.request('DELETE', 'trips/1'), isEmpty);
    },
  );

  test('preserves field errors for forms', () async {
    final api = ApiClient(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'errors': {
              'max_budget': ['Budget is too low.'],
            },
          }),
          422,
        ),
      ),
    );
    await expectLater(
      api.request('POST', 'trips'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.fields['max_budget'],
          'budget errors',
          ['Budget is too low.'],
        ),
      ),
    );
  });

  test(
    'rate limits expose Retry-After instead of immediately retrying',
    () async {
      var requests = 0;
      final api = ApiClient(
        client: MockClient((_) async {
          requests++;
          return http.Response('{}', 429, headers: {'retry-after': '42'});
        }),
      );
      await expectLater(
        api.request('POST', 'bookings'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.retryAfter,
            'retry delay',
            const Duration(seconds: 42),
          ),
        ),
      );
      expect(requests, 1);
    },
  );

  test('rejects non-JSON responses without displaying server HTML', () async {
    final api = ApiClient(
      client: MockClient(
        (_) async => http.Response('<html>private diagnostic</html>', 500),
      ),
    );
    await expectLater(
      api.request('POST', 'bookings'),
      throwsA(
        isA<ApiException>()
            .having(
              (e) => e.message,
              'safe message',
              isNot(contains('private diagnostic')),
            )
            .having((e) => e.outcomeMayBeUnknown, 'uncertain outcome', true),
      ),
    );
  });

  test('clears an expired persisted session', () async {
    final sessions = MemorySessions()..value = 'expired';
    final api = ApiClient(
      client: MockClient((_) async => http.Response('{}', 401)),
    );
    var expired = false;
    api.onUnauthenticated = () => expired = true;
    final repo = TravelRepository(api, sessions);
    await expectLater(repo.restoreSession(), throwsA(isA<ApiException>()));
    expect(api.token, isNull);
    expect(sessions.value, isNull);
    expect(expired, isTrue);
  });

  test('a network failure does not discard the stored session', () async {
    final sessions = MemorySessions()..value = 'still-valid';
    final repo = TravelRepository(
      ApiClient(
        client: MockClient((_) async {
          throw http.ClientException('Offline');
        }),
      ),
      sessions,
    );
    await expectLater(repo.restoreSession(), throwsA(isA<ApiException>()));
    expect(sessions.value, 'still-valid');
  });

  test(
    'booking retries preserve the same idempotency key and guest body',
    () async {
      final requests = <http.Request>[];
      final repo = TravelRepository(
        ApiClient(
          client: MockClient((request) async {
            requests.add(request);
            return http.Response(
              '{"data":{"id":"booking-1","status":"confirmed"}}',
              200,
            );
          }),
        ),
        MemorySessions(),
      );
      final key = TravelRepository.newIdempotencyKey();
      for (var attempt = 0; attempt < 2; attempt++) {
        await repo.confirmBooking(
          quoteId: 'quote-1',
          guest: {'given_name': 'Test'},
          idempotencyKey: key,
          testModeConfirmed: true,
        );
      }
      expect(requests[0].headers['Idempotency-Key'], key);
      expect(requests[1].headers['Idempotency-Key'], key);
      expect(requests[0].body, requests[1].body);
      expect(key, isNot(TravelRepository.newIdempotencyKey()));
    },
  );
}
