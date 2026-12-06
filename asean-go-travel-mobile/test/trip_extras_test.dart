import 'package:asean_go_travel/screens/shell.dart';
import 'package:asean_go_travel/screens/trips.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

Future<void> reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('trip shows local money and named restaurants', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = fakeState(signedIn: true);
    await state.initialize();
    await tester.pumpWidget(
      testScreen(state, TripDetailScreen(initial: fixtureTrip())),
    );
    await tester.pumpAndSettle();
    // RM 1265.00 x 8.13 = 10,284 baht
    expect(find.text('≈ ฿ 10,284 in Bangkok'), findsOneWidget);
    await reveal(tester, find.text('Money in Bangkok'));
    expect(find.text('RM 1 ≈ ฿ 8.13'), findsOneWidget);
    await reveal(tester, find.text('Where to eat in Bangkok'));
    await reveal(tester, find.text('Thipsamai'));
    expect(find.text('Try: pad thai wrapped in egg'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home lists popular destinations with pictures', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = fakeState(signedIn: true);
    await state.initialize();
    await tester.pumpWidget(testScreen(state, HomeScreen(onTrips: () {})));
    await tester.pumpAndSettle();
    await reveal(tester, find.text('Popular destinations'));
    expect(find.text('Bangkok'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
