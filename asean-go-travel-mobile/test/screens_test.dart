import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:asean_go_travel/main.dart';
import 'package:asean_go_travel/screens/auth.dart';
import 'package:asean_go_travel/screens/shell.dart';
import 'package:asean_go_travel/screens/trips.dart';
import 'package:asean_go_travel/screens/bookings.dart';
import 'package:asean_go_travel/screens/profile.dart';
import 'package:asean_go_travel/screens/preferences.dart';
import 'package:asean_go_travel/ui/city_image.dart';
import 'package:asean_go_travel/ui/design.dart';
import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  testWidgets('sign in validates required fields before any API request', (
    tester,
  ) async {
    final state = fakeState();
    await tester.pumpWidget(TravelApp(state: state));
    await tester.pumpAndSettle();
    final button = find.widgetWithText(FilledButton, 'Sign in');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter a valid email'), findsOneWidget);
    expect(find.textContaining('Please complete this field'), findsOneWidget);
    expect(state.user, isNull);
  });
  testWidgets(
    'sign in connects to the API and opens the labelled home navigation',
    (tester) async {
      final state = fakeState();
      await tester.pumpWidget(TravelApp(state: state));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'aminah@example.test',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');
      final button = find.widgetWithText(FilledButton, 'Sign in');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text('Hello, Aminah.'), findsOneWidget);
      expect(find.text('My trips'), findsOneWidget);
      expect(find.text('Bookings'), findsOneWidget);
      expect(state.repository.api.token, 'test-token');
    },
  );

  final screens = <String, Widget Function()>{
    'login': () => const AuthScreen(),
    'forgot password': () => const ForgotPasswordScreen(),
    'home': () => const HomeShell(),
    'planner': () => const PlanTripScreen(),
    'trip overview': () => TripDetailScreen(initial: fixtureTrip()),
    'itinerary': () => ItineraryScreen(trip: fixtureTrip()),
    'trip history': () => const Scaffold(body: TripListScreen()),
    'traveller details': () =>
        GuestDetailsScreen(trip: fixtureTrip(), kind: 'flight'),
    'booking review': () => BookingReviewScreen(
      trip: fixtureTrip(),
      kind: 'flight',
      guest: fixtureGuest(),
    ),
    'booking history': () => const Scaffold(body: BookingListScreen()),
    'booking result': () =>
        BookingDetailScreen(initial: fixtureBooking(), result: true),
    'profile': () => const Scaffold(body: ProfileScreen()),
    'password change': () => const AccountUpdateScreen(),
    'email change': () => const AccountUpdateScreen(emailMode: true),
    'travel preferences': () => const PreferencesScreen(),
    'choose a flight': () =>
        ChooseOptionScreen(trip: fixtureTrip(), kind: 'flight'),
    'choose a hotel': () =>
        ChooseOptionScreen(trip: fixtureTrip(), kind: 'hotel'),
  };
  for (final scale in [1.0, 2.0]) {
    for (final entry in screens.entries) {
      testWidgets('${entry.key} fits a narrow phone at ${scale}x text', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final state = fakeState(signedIn: true);
        await state.initialize();
        await tester.pumpWidget(testScreen(state, entry.value(), scale: scale));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // Scroll through the actual form/cards to catch errors below the fold.
        final scroll = find.byType(Scrollable).first;
        for (var i = 0; i < 18; i++) {
          await tester.drag(scroll, const Offset(0, -500));
          await tester.pump();
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
  testWidgets('Malay profile and enlarged text controls are available', (
    tester,
  ) async {
    final state = fakeState(signedIn: true);
    await state.initialize();
    state.language = 'ms';
    await tester.pumpWidget(
      testScreen(state, const Scaffold(body: ProfileScreen()), scale: 2),
    );
    await tester.pumpAndSettle();
    expect(find.text('Profil anda'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Saiz teks'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Saiz teks'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'review requires explicit confirmation and prevents duplicate taps',
    (tester) async {
      var confirmations = 0;
      final state = fakeState(
        client: MockClient((request) async {
          if (request.url.path.endsWith('booking-quotes')) {
            return http.Response(
              jsonEncode({
                'data': {
                  'id': 'quote',
                  'amount': '410.00',
                  'plan_total': '1265.00',
                  'expires_at': DateTime.now()
                      .add(const Duration(minutes: 5))
                      .toIso8601String(),
                },
              }),
              200,
            );
          }
          confirmations++;
          expect(jsonDecode(request.body)['test_mode_confirmed'], true);
          expect(request.headers['Idempotency-Key'], isNotEmpty);
          return http.Response(jsonEncode({'data': fixtureBooking()}), 200);
        }),
      );
      await tester.pumpWidget(
        testScreen(
          state,
          BookingReviewScreen(
            trip: fixtureTrip(),
            kind: 'flight',
            guest: fixtureGuest(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final confirm = find.widgetWithText(FilledButton, 'Confirm booking');
      await tester.ensureVisible(confirm);
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
      final checkbox = find.byType(CheckboxListTile);
      await tester.ensureVisible(checkbox);
      await tester.pumpAndSettle();
      await tester.tap(checkbox);
      await tester.pump();
      await tester.ensureVisible(confirm);
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(confirmations, 1);
      expect(find.text('Your booking is confirmed'), findsOneWidget);
    },
  );

  test('key readable colour pairs meet normal-text contrast', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance();
      final y = b.computeLuminance();
      return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
    }

    for (final pair in [
      [Palette.ink, Palette.cream],
      [Palette.muted, Colors.white],
      [Colors.white, Palette.teal],
      [Palette.ink, Palette.gold],
      [Palette.ink, Palette.mint],
      [Palette.error, const Color(0xFFFFEBE7)],
    ]) {
      expect(contrast(pair[0], pair[1]), greaterThanOrEqualTo(4.5));
    }
  });

  testWidgets(
    'registration remains readable at 200% and checks password confirmation',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final state = fakeState();
      await tester.pumpWidget(testScreen(state, const AuthScreen(), scale: 2));
      await tester.pumpAndSettle();
      final register = find.text('New here? Create an account');
      await tester.scrollUntilVisible(
        register,
        400,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(register);
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNWidgets(4));
      await tester.enterText(find.byType(TextFormField).at(0), 'Aminah');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'aminah@example.test',
      );
      await tester.enterText(find.byType(TextFormField).at(2), 'password123');
      await tester.enterText(find.byType(TextFormField).at(3), 'different');
      final submit = find.widgetWithText(FilledButton, 'Create account');
      await tester.ensureVisible(submit);
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('Passwords do not match.'), findsOneWidget);
      expect(state.user, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('date dialog fits a narrow phone with enlarged text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = fakeState();
    await tester.pumpWidget(
      testScreen(state, const PlanTripScreen(), scale: 2),
    );
    await tester.pumpAndSettle();
    final button = find.text('Choose departure date');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'expired quote cannot be confirmed and offers an explicit refresh',
    (tester) async {
      final state = fakeState(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'data': {
                'id': 'expired',
                'amount': '410.00',
                'plan_total': '1265.00',
                'expires_at': DateTime.now()
                    .subtract(const Duration(minutes: 1))
                    .toIso8601String(),
              },
            }),
            200,
          ),
        ),
      );
      await tester.pumpWidget(
        testScreen(
          state,
          BookingReviewScreen(
            trip: fixtureTrip(),
            kind: 'flight',
            guest: fixtureGuest(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final confirm = find.widgetWithText(FilledButton, 'Confirm booking');
      await tester.ensureVisible(confirm);
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
      expect(find.text('Get a fresh quote'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('planner sends the chosen preferences with the trip request', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Map<String, dynamic>? sent;
    final state = fakeState(
      signedIn: true,
      client: MockClient((request) async {
        final path = request.url.path;
        Object data;
        if (path.endsWith('/profile')) {
          data = {'data': fixtureUser};
        } else if (path.endsWith('/destinations')) {
          data = {
            'data': [
              {'code': 'KUL', 'name': 'Kuala Lumpur'},
              {'code': 'BKK', 'name': 'Bangkok'},
            ],
          };
        } else {
          if (path.endsWith('/trips') && request.method == 'POST') {
            sent = jsonDecode(request.body) as Map<String, dynamic>;
          }
          data = {'data': fixtureTrip()};
        }
        return http.Response(
          jsonEncode(data),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    await state.initialize();
    await tester.pumpWidget(testScreen(state, const PlanTripScreen()));
    await tester.pumpAndSettle();
    final open = find.text('Choose flight time, hotel and pace');
    await reveal(tester, open, 300);
    await tester.tap(open);
    await tester.pumpAndSettle();
    expect(find.text('What suits you best?'), findsOneWidget);
    await tester.ensureVisible(find.text('Morning'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Morning'));
    await tester.pump();
    final comfort = find.text('Comfort (more space, quieter)');
    await reveal(tester, comfort, 300);
    await tester.tap(comfort);
    await tester.pump();
    final hospital = find.text('Hospital nearby');
    await reveal(tester, hospital, 300);
    await tester.tap(hospital);
    await tester.pump();
    final use = find.text('Use these preferences');
    await reveal(tester, use, 300);
    await tester.tap(use);
    await tester.pumpAndSettle();
    expect(find.textContaining('Morning flight'), findsOneWidget);

    // Fill in dates with the date picker, then submit.
    final departure = find.text('Choose departure date');
    await reveal(tester, departure, -300);
    await tester.tap(departure);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose return date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose date'));
    await tester.pumpAndSettle();
    final create = find.text('Create my travel plan');
    await reveal(tester, create, 300);
    await tester.tap(create);
    await tester.pumpAndSettle();
    expect(sent, isNotNull);
    final prefs = sent!['preferences'] as Map<String, dynamic>;
    expect(prefs['flight_time'], 'morning');
    expect(prefs['hotel_level'], 'comfort');
    expect(prefs['hotel_needs'], ['near_hospital']);
    await reveal(tester, find.text('Why we chose this'), 300);
  });
  testWidgets('choosing another hotel sends the option and returns the plan', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Map<String, dynamic>? sent;
    final state = fakeState(
      signedIn: true,
      client: MockClient((request) async {
        if (request.url.path.endsWith('/selection')) {
          sent = jsonDecode(request.body) as Map<String, dynamic>;
        }
        final path = request.url.path;
        final data = path.endsWith('/options')
            ? {'data': fixtureOptions()}
            : path.endsWith('/profile')
            ? {'data': fixtureUser}
            : {'data': fixtureTrip()};
        return http.Response(
          jsonEncode(data),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    await state.initialize();
    await tester.pumpWidget(
      testScreen(state, TripDetailScreen(initial: fixtureTrip())),
    );
    await tester.pumpAndSettle();
    await reveal(tester, find.text('Why we chose this'), 300);
    final change = find.text('Choose a different hotel');
    await reveal(tester, change, 300);
    await tester.tap(change);
    await tester.pumpAndSettle();
    expect(find.text('Garden Comfort Hotel'), findsOneWidget);
    expect(find.text('Your current choice'), findsOneWidget);
    final choose = find.text('Choose this hotel');
    expect(choose, findsNWidgets(2));
    await reveal(tester, choose.last, 300);
    await tester.tap(choose.last);
    await tester.pumpAndSettle();
    expect(sent, {'kind': 'hotel', 'option_code': 'CMF'});
    expect(find.text('Other hotels'), findsNothing);
    await reveal(tester, find.text('Your hotel has been changed.'), -300);
  });
  testWidgets('planner shows a picture of the chosen city and changes it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = fakeState(signedIn: true);
    await state.initialize();
    await tester.pumpWidget(testScreen(state, const PlanTripScreen()));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Illustration of Kuala Lumpur'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Illustration of Bangkok'), findsOneWidget);
    final to = find.text('Bangkok (BKK)');
    await reveal(tester, to, 300);
    await tester.tap(to);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Penang (PEN)').last);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Illustration of Penang'), findsOneWidget);
    expect(find.bySemanticsLabel('Illustration of Bangkok'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'every supported city has a picture and unknown cities fall back',
    (tester) async {
      final state = fakeState();
      await tester.pumpWidget(
        testScreen(
          state,
          Scaffold(
            body: ListView(
              children: [
                for (final code in CityImage.codes) CityImage(code, height: 60),
                const CityImage('XYZ', height: 60),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Image), findsNWidgets(CityImage.codes.length));
      expect(find.byIcon(Icons.landscape_outlined), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

/// Scroll until [finder] is built and fully on screen, so taps hit it.
Future<void> reveal(WidgetTester tester, Finder finder, double delta) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      delta,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}
