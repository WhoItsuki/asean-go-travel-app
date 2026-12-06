import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:asean_go_travel/core/api_client.dart';
import 'package:asean_go_travel/core/app_state.dart';
import 'package:asean_go_travel/core/session_store.dart';
import 'package:asean_go_travel/core/travel_repository.dart';
import 'package:asean_go_travel/ui/design.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class MemoryStore implements SessionStore, PreferencesStore {
  String? token;
  final values = <String, String>{};
  @override
  Future<String?> readToken() async => token;
  @override
  Future<void> saveToken(String value) async {
    token = value;
  }

  @override
  Future<void> clearToken() async {
    token = null;
  }

  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}

final fixtureUser = <String, dynamic>{
  'user_id': 1,
  'name': 'Aminah',
  'email': 'aminah@example.test',
  'preferred_language': 'en',
  'email_verified_at': null,
};
Json fixtureTrip() {
  final start = DateUtils.dateOnly(
    DateTime.now(),
  ).add(const Duration(days: 20));
  final end = start.add(const Duration(days: 2));
  return {
    'id': 1,
    'origin': 'KUL',
    'destination': 'Bangkok',
    'destination_code': 'BKK',
    'country_code': 'TH',
    'start_date': isoDate(start),
    'end_date': isoDate(end),
    'status': 'draft',
    'max_budget': '3000.00',
    'total_estimated_cost': '1265.00',
    'currency': 'MYR',
    'local_currency': {
      'code': 'THB',
      'symbol': '฿',
      'name': 'Thai baht',
      'name_ms': 'Baht Thailand',
      'decimals': 0,
      'rate': 8.13,
      'rate_date': null,
      'rate_source': 'estimate',
    },
    'home_currency': {
      'code': 'MYR',
      'symbol': 'RM',
      'name': 'Malaysian ringgit',
      'decimals': 2,
      'rate': 1,
      'rate_source': 'same',
    },
    'restaurants': [
      {
        'name': 'Thipsamai',
        'area': 'Maha Chai Road, Old Town',
        'cuisine': 'Pad thai specialist',
        'cuisine_ms': 'Pakar pad thai',
        'dish': 'pad thai wrapped in egg',
        'dish_ms': 'pad thai berbalut telur',
        'price': 1,
      },
    ],
    'data_source': 'local-sandbox',
    'ai_source': 'gemini',
    'preferences': {
      'flight_time': 'midday',
      'prefer_direct': true,
      'hotel_level': 'standard',
      'hotel_needs': ['lift'],
      'pace': 'relaxed',
      'interests': ['food'],
    },
    'selection': {
      'source': 'gemini',
      'reason':
          'A midday direct flight lets you travel without an early start, and the hotel has a lift.',
      'can_change': true,
    },
    'cost_breakdown': {
      'flights': '410.00',
      'accommodation': '320.00',
      'food_estimate': '180.00',
      'activities_estimate': '120.00',
      'local_transport_estimate': '120.00',
      'contingency_estimate': '115.00',
    },
    'bookings': [],
    'flights': [
      {
        'airline_name': 'FYP Sandbox Air (fictional)',
        'flight_number': 'SIM100',
        'price': '410.00',
        'option_code': 'MD',
        'option': {
          'time_of_day': 'midday',
          'stops': 0,
          'depart': '11:30',
          'arrive': '13:30',
        },
        'itineraries': [
          {
            'segments': [
              {
                'departure': {
                  'iataCode': 'KUL',
                  'at': '${isoDate(start)}T09:00:00',
                },
                'arrival': {
                  'iataCode': 'BKK',
                  'at': '${isoDate(start)}T11:00:00',
                },
              },
            ],
          },
        ],
      },
    ],
    'accommodations': [
      {
        'name': 'FYP Sandbox Stay — Bangkok (fictional)',
        'price': '320.00',
        'option_code': 'STD',
        'option': {
          'level': 'standard',
          'stars': 3,
          'features': ['lift', 'near_transit'],
        },
        'check_in_date': isoDate(start),
        'check_out_date': isoDate(end),
      },
    ],
    'weather': {
      'available': false,
      'summary': 'Check the forecast closer to departure.',
      'tips': ['Plan regular rest breaks and carry drinking water.'],
    },
    'itinerary': List.generate(
      3,
      (i) => {
        'day': i + 1,
        'title': i == 0 ? 'Arrive and settle in' : 'Explore at your own pace',
        'activities': [
          'Breakfast and a gentle start',
          'A short visit with a rest stop',
          'Return to the hotel and relax',
        ],
        'safety_tags': ['Rest breaks', 'Accessibility unverified'],
      },
    ),
  };
}

Json fixtureOptions() => {
  'flights': {
    'locked_by_booking': false,
    'options': [
      {
        'option_code': 'AM',
        'selected': false,
        'available': true,
        'price': '451.00',
        'plan_total': '1310.10',
        'fits_budget': true,
        'matches_preferences': false,
        'airline_name': 'Sunrise Air (fictional)',
        'flight_number': 'SR210',
        'time_of_day': 'morning',
        'depart': '08:00',
        'arrive': '10:00',
        'stops': 0,
      },
      {
        'option_code': 'MD',
        'selected': true,
        'available': true,
        'price': '410.00',
        'plan_total': '1265.00',
        'fits_budget': true,
        'matches_preferences': true,
        'airline_name': 'FYP Sandbox Air (fictional)',
        'flight_number': 'SIM100',
        'time_of_day': 'midday',
        'depart': '11:30',
        'arrive': '13:30',
        'stops': 0,
      },
      {
        'option_code': 'PM',
        'selected': false,
        'available': false,
        'price': null,
        'plan_total': null,
        'fits_budget': false,
        'matches_preferences': false,
        'airline_name': 'Saver Jet (fictional)',
        'flight_number': 'SJ880',
        'time_of_day': 'evening',
        'depart': '19:30',
        'arrive': '23:15',
        'stops': 1,
      },
    ],
  },
  'hotels': {
    'locked_by_booking': false,
    'options': [
      {
        'option_code': 'BUD',
        'selected': false,
        'available': true,
        'price': '224.00',
        'plan_total': '1159.40',
        'fits_budget': true,
        'matches_preferences': false,
        'name': 'Budget Inn',
        'level': 'budget',
        'stars': 2,
        'features': ['lift'],
      },
      {
        'option_code': 'STD',
        'selected': true,
        'available': true,
        'price': '320.00',
        'plan_total': '1265.00',
        'fits_budget': true,
        'matches_preferences': true,
        'name': 'FYP Sandbox Stay',
        'level': 'standard',
        'stars': 3,
        'features': ['lift', 'near_transit'],
      },
      {
        'option_code': 'CMF',
        'selected': false,
        'available': true,
        'price': '464.00',
        'plan_total': '1423.40',
        'fits_budget': true,
        'matches_preferences': false,
        'name': 'Garden Comfort Hotel',
        'level': 'comfort',
        'stars': 4,
        'features': [
          'lift',
          'ground_floor_rooms',
          'near_hospital',
          'quiet',
          'near_transit',
        ],
      },
    ],
  },
};

Json fixtureBooking() => {
  'id': 'test-booking',
  'trip_plan_id': 1,
  'kind': 'flight',
  'status': 'confirmed',
  'provider': 'local-sandbox',
  'booking_reference': 'AGT-123456',
  'traveller': {
    'name': 'MS Aminah Abdullah',
    'email': 'aminah@example.test',
    'phone_number': '+60123456789',
  },
  'amount': '410.00',
  'currency': 'MYR',
  'confirmed_at': DateTime.now().toIso8601String(),
};
Json fixtureGuest() => {
  'given_name': 'Aminah',
  'family_name': 'Abdullah',
  'born_on': '1960-01-01',
  'title': 'ms',
  'gender': 'f',
  'email': 'aminah@example.test',
  'phone_number': '+60123456789',
};

AppState fakeState({bool signedIn = false, MockClient? client}) {
  final store = MemoryStore()..token = signedIn ? 'test-token' : null;
  final api = ApiClient(
    client:
        client ??
        MockClient((request) async {
          final path = request.url.path;
          Json data;
          if (path.endsWith('/profile')) {
            data = {'data': fixtureUser};
          } else if (path.endsWith('/auth/login') ||
              path.endsWith('/auth/register')) {
            data = {
              'data': {'token': 'test-token', 'user': fixtureUser},
            };
          } else if (path.endsWith('/destinations')) {
            data = {
              'data': [
                {'code': 'KUL', 'name': 'Kuala Lumpur'},
                {'code': 'BKK', 'name': 'Bangkok'},
                {'code': 'PEN', 'name': 'Penang'},
              ],
            };
          } else if (path.endsWith('/booking-quotes')) {
            data = {
              'data': {
                'id': 'quote-1',
                'amount': '410.00',
                'plan_total': '1265.00',
                'expires_at': DateTime.now()
                    .add(const Duration(minutes: 5))
                    .toUtc()
                    .toIso8601String(),
              },
            };
          } else if (path.endsWith('/bookings')) {
            data = request.method == 'POST'
                ? {'data': fixtureBooking()}
                : {
                    'data': [fixtureBooking()],
                    'prev_page_url': null,
                    'next_page_url': null,
                  };
          } else if (path.endsWith('/options')) {
            data = {'data': fixtureOptions()};
          } else if (path.endsWith('/selection')) {
            data = {'data': fixtureTrip()};
          } else if (path.endsWith('/trips') && request.method == 'GET') {
            data = {
              'data': [fixtureTrip()],
              'links': {'next': null, 'prev': null},
            };
          } else if (path.endsWith('/trips') || path.endsWith('/trips/1')) {
            data = {'data': fixtureTrip()};
          } else {
            data = {'data': fixtureBooking()};
          }
          return http.Response(
            jsonEncode(data),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
  );
  return AppState(TravelRepository(api, store), preferences: store);
}

Widget testScreen(AppState state, Widget screen, {double scale = 1}) =>
    AppScope(
      state: state,
      child: MaterialApp(
        theme: travelTheme(),
        locale: state.language == 'en'
            ? const Locale('en', 'GB')
            : const Locale('ms'),
        supportedLocales: const [Locale('en', 'GB'), Locale('ms')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: screen,
      ),
    );

Future<void> loadFonts() async {
  final loader = FontLoader('Roboto');
  for (final name in ['Regular', 'Medium', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/Roboto-$name.ttf'));
  }
  await loader.load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
}
