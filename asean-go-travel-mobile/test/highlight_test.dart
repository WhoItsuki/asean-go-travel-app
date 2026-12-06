import 'package:asean_go_travel/ui/highlight.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

List<String> bold(String text, List<String> names) =>
    highlightSpans(text, names)
        .where((s) => s.style?.fontWeight == FontWeight.w800)
        .map((s) => s.text!)
        .toList();

void main() {
  test('temperatures, prices and times are highlighted', () {
    expect(bold('Maximum temperature: 34.5°C.', []), ['34.5°C']);
    expect(bold('Maximum temperature: 34.5 C.', []), ['34.5 C']);
    expect(bold('Fly at 08:30 for RM 1,265.00, 60% rain', []), [
      '08:30',
      'RM 1,265.00',
      '60%',
    ]);
  });

  test('restaurant, hotel and place names are bold, longest first', () {
    expect(
      bold(
        'Lunch at Nasi Padang Pagi Sore (Menteng) then rest at Harbourview Hotel',
        ['Nasi Padang Pagi Sore', 'Harbourview Hotel', 'hotel'],
      ),
      ['Nasi Padang Pagi Sore', 'Harbourview Hotel'],
    );
    expect(bold('Visit penang hill', ['Penang', 'Penang Hill']), [
      'penang hill',
    ]);
  });

  test('trip names include restaurants, places and hotels', () {
    final names = tripNames({
      'restaurants': [
        {'name': 'Thipsamai'},
      ],
      'attractions': ['Wat Arun'],
      'accommodations': [
        {'name': 'Garden Comfort Hotel'},
      ],
    });
    expect(
      names,
      containsAll(['Thipsamai', 'Wat Arun', 'Garden Comfort Hotel']),
    );
  });
}
