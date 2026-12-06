import 'package:asean_go_travel/ui/booking_pdf.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  String en(String en, String ms) => en;

  for (final kind in ['flight', 'hotel']) {
    test('printable $kind confirmation builds a PDF', () async {
      final bytes = await buildBookingPdf(
        booking: {...fixtureBooking(), 'kind': kind},
        trip: fixtureTrip(),
        t: en,
        optionText: 'Morning · Direct',
      );
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      expect(bytes.length, greaterThan(1000));
    });
  }

  test('confirmation still builds without trip details', () async {
    final bytes = await buildBookingPdf(booking: fixtureBooking(), t: en);
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}
