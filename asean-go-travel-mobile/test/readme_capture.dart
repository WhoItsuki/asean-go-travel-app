import 'package:asean_go_travel/screens/auth.dart';
import 'package:asean_go_travel/screens/bookings.dart';
import 'package:asean_go_travel/screens/shell.dart';
import 'package:asean_go_travel/screens/trips.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// Sample trip used only for the README screenshots.
Map<String, dynamic> showcaseTrip() {
  Map<String, dynamic> place(
    String name,
    String area,
    String cuisine,
    String dish,
    int price,
  ) => {
    'name': name,
    'area': area,
    'cuisine': cuisine,
    'cuisine_ms': cuisine,
    'dish': dish,
    'dish_ms': dish,
    'price': price,
  };
  final trip = fixtureTrip();
  trip['destination'] = 'Jakarta';
  trip['destination_code'] = 'JKT';
  trip['country_code'] = 'ID';
  trip['local_currency'] = {
    'code': 'IDR',
    'symbol': 'Rp',
    'name': 'Indonesian rupiah',
    'name_ms': 'Rupiah Indonesia',
    'decimals': 0,
    'rate': 4401.59,
    'rate_date': '2026-12-04',
    'rate_source': 'live',
  };
  final flight = trip['flights'][0];
  flight['airline_name'] = 'Nusantara Airways';
  flight['flight_number'] = 'NA 214';
  for (final segment in flight['itineraries'][0]['segments']) {
    segment['arrival']['iataCode'] = 'CGK';
  }
  trip['accommodations'][0]['name'] = 'Harbourview Hotel — Jakarta';
  trip['preferences']['interests'] = ['food', 'culture', 'religious_sites'];
  trip['attractions'] = [
    'National Monument (Monas)',
    'Istiqlal Mosque',
    'Kota Tua and Fatahillah Museum',
  ];
  trip['restaurants'] = [
    place(
      'Nasi Padang Pagi Sore',
      'Several branches',
      'Padang (Minangkabau)',
      'beef rendang, gulai and sambal ijo',
      2,
    ),
    place(
      'Sate Khas Senayan',
      'Several branches',
      'Indonesian',
      'chicken and beef satay with lontong',
      2,
    ),
    place(
      "Soto Betawi H. Ma'ruf",
      'Cikini',
      'Betawi (Jakarta)',
      'soto Betawi beef soup',
      1,
    ),
  ];
  trip['weather'] = {
    'available': true,
    'summary': 'Maximum temperature: 33.8°C.',
    'max_temperature': 33.8,
    'rain_chance': 75,
    'tips': [
      'Take regular rest breaks and drink water.',
      'Hot weather: avoid midday walks and choose shaded places.',
      'Rain is likely: carry an umbrella and plan indoor alternatives.',
    ],
  };
  trip['itinerary'] = [
    {
      'day': 1,
      'title': 'Arrival and a Padang dinner',
      'activities': [
        'Take the 11:30 direct flight with Nusantara Airways and check in at Harbourview Hotel — Jakarta.',
        'Dinner at Nasi Padang Pagi Sore (Several branches) — try the beef rendang, gulai and sambal ijo.',
        'Rest at Harbourview Hotel — Jakarta.',
      ],
      'safety_tags': ['Easy Walks (suggested)', 'Rest breaks'],
    },
    {
      'day': 2,
      'title': 'Monas and Istiqlal',
      'activities': [
        'Visit National Monument (Monas) (Merdeka Square) at your own pace, before the midday heat.',
        'Lunch at Sate Khas Senayan (Several branches) — try the chicken and beef satay with lontong.',
        'Visit Istiqlal Mosque (Central Jakarta) (dress modestly).',
      ],
      'safety_tags': ['Easy Walks (suggested)', 'Rest breaks'],
    },
    {
      'day': 3,
      'title': 'Old Town and flight home',
      'activities': [
        'Visit Kota Tua and Fatahillah Museum (Old Town) — taxi about RM 25.',
        'Return flight at 16:30 with Nusantara Airways.',
      ],
      'safety_tags': ['Rest breaks'],
    },
  ];
  return trip;
}

Future<void> loadImages(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await tester.pumpAndSettle();
}

// Run with: flutter test test/readme_capture.dart --update-goldens
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  final shots = <String, (Widget Function(), String?)>{
    'sign-in': (() => const AuthScreen(), null),
    'home': (() => const HomeShell(), null),
    'popular': (() => const HomeShell(), 'Popular destinations'),
    'planner': (() => const PlanTripScreen(initialDestination: 'BKK'), null),
    'trip-overview': (() => TripDetailScreen(initial: showcaseTrip()), null),
    'local-currency': (
      () => TripDetailScreen(initial: showcaseTrip()),
      'Money in Jakarta',
    ),
    'where-to-eat': (
      () => TripDetailScreen(initial: showcaseTrip()),
      'Where to eat in Jakarta',
    ),
    'weather': (
      () => TripDetailScreen(initial: showcaseTrip()),
      'Weather & preparation',
    ),
    'itinerary': (() => ItineraryScreen(trip: showcaseTrip()), 'Day 1'),
    'booking-review': (
      () => BookingReviewScreen(
        trip: showcaseTrip(),
        kind: 'flight',
        guest: fixtureGuest(),
      ),
      null,
    ),
  };
  for (final MapEntry(key: name, value: (build, scrollTo)) in shots.entries) {
    testWidgets('readme $name', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final state = fakeState(signedIn: true);
      await state.initialize();
      await tester.pumpWidget(
        testScreen(
          state,
          RepaintBoundary(key: const Key('capture'), child: build()),
        ),
      );
      await tester.pumpAndSettle();
      if (scrollTo != null) {
        final any = find.text(scrollTo);
        if (any.evaluate().isEmpty) {
          await tester.scrollUntilVisible(
            any,
            300,
            scrollable: find.byType(Scrollable).first,
          );
        }
        final target = any.first;
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        // Bring the heading near the top of the screen.
        await tester.drag(
          find.byType(Scrollable).first,
          Offset(0, 90 - tester.getTopLeft(target).dy),
        );
        await tester.pumpAndSettle();
      }
      await loadImages(tester);
      await expectLater(
        find.byKey(const Key('capture')),
        matchesGoldenFile('../docs/screenshots/readme/$name.png'),
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
}
