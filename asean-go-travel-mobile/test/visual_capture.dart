import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:asean_go_travel/screens/auth.dart';
import 'package:asean_go_travel/screens/shell.dart';
import 'package:asean_go_travel/screens/trips.dart';
import 'package:asean_go_travel/screens/bookings.dart';
import 'package:asean_go_travel/screens/profile.dart';
import 'support.dart';

// Run explicitly with --update-goldens to export design review screenshots.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  final screens = <String, Widget Function()>{
    'login': () => const AuthScreen(),
    'home': () => const HomeShell(),
    'trip-overview': () => TripDetailScreen(initial: fixtureTrip()),
    'itinerary': () => ItineraryScreen(trip: fixtureTrip()),
    'booking-review': () => BookingReviewScreen(
      trip: fixtureTrip(),
      kind: 'hotel',
      guest: fixtureGuest(),
    ),
    'profile': () => const Scaffold(body: ProfileScreen()),
  };
  for (final entry in screens.entries) {
    testWidgets('capture ${entry.key}', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final state = fakeState(signedIn: true);
      await state.initialize();
      await tester.pumpWidget(
        testScreen(
          state,
          RepaintBoundary(key: const Key('capture'), child: entry.value()),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const Key('capture')),
        matchesGoldenFile('../docs/screenshots/${entry.key}.png'),
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
}
