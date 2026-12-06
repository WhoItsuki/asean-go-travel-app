import 'package:flutter/material.dart';
import 'design.dart';

/// Matches facts worth spotting at a glance: temperatures (34.5°C),
/// prices (RM 120.00, ฿ 1,200), times (08:30) and percentages (60%).
final _facts = RegExp(
  r'-?\d+(?:\.\d+)?\s?°\s?C\b|\d+(?:\.\d+)?\s?C\b(?=\.|,|\s|$)|'
  r'(?:RM|S\$|Rp|฿)\s?\d[\d,]*(?:\.\d+)?|\b\d{1,2}:\d{2}\b|\b\d{1,3}\s?%',
);

/// Text with important parts emphasised: [names] (restaurants, hotels,
/// places) in bold teal, and temperatures, prices and times in a gold
/// highlight. Matching ignores case and keeps the original spelling.
class HighlightedText extends StatelessWidget {
  const HighlightedText(
    this.text, {
    super.key,
    this.names = const [],
    this.style,
  });
  final String text;
  final Iterable<String> names;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) =>
      Text.rich(TextSpan(children: highlightSpans(text, names)), style: style);
}

const _nameStyle = TextStyle(fontWeight: FontWeight.w800, color: Palette.teal);
const _factStyle = TextStyle(
  fontWeight: FontWeight.w800,
  color: Palette.ink,
  backgroundColor: Color(0x66E3BE69),
);

/// Splits [text] into plain and emphasised spans.
List<TextSpan> highlightSpans(String text, Iterable<String> names) {
  final wanted =
      names.map((n) => n.trim()).where((n) => n.length > 2).toSet().toList()
        // Longest first, so "Penang Hill" wins over "Penang".
        ..sort((a, b) => b.length.compareTo(a.length));
  final ranges = <(int, int, TextStyle)>[];
  bool free(int s, int e) => ranges.every((r) => e <= r.$1 || s >= r.$2);
  final lower = text.toLowerCase();
  for (final name in wanted) {
    var at = lower.indexOf(name.toLowerCase());
    while (at >= 0) {
      final end = at + name.length;
      if (free(at, end)) ranges.add((at, end, _nameStyle));
      at = lower.indexOf(name.toLowerCase(), end);
    }
  }
  for (final m in _facts.allMatches(text)) {
    if (free(m.start, m.end)) ranges.add((m.start, m.end, _factStyle));
  }
  ranges.sort((a, b) => a.$1.compareTo(b.$1));
  final spans = <TextSpan>[];
  var pos = 0;
  for (final (start, end, style) in ranges) {
    if (start > pos) spans.add(TextSpan(text: text.substring(pos, start)));
    spans.add(TextSpan(text: text.substring(start, end), style: style));
    pos = end;
  }
  if (pos < text.length) spans.add(TextSpan(text: text.substring(pos)));
  return spans;
}

/// Restaurant, hotel, place and airline names known for a trip, for bolding.
List<String> tripNames(Map trip) => [
  for (final r in (trip['restaurants'] ?? const []) as List) '${r['name']}',
  for (final a in (trip['attractions'] ?? const []) as List) '$a',
  for (final h in (trip['accommodations'] ?? const []) as List) '${h['name']}',
  for (final f in (trip['flights'] ?? const []) as List) '${f['airline_name']}',
  if ((trip['hotel'] as Map?)?['name'] != null) '${trip['hotel']['name']}',
  'the hotel',
  'hotel',
];
