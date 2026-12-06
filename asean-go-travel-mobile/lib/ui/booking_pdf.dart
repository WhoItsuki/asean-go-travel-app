import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/api_client.dart';
import 'design.dart';

typedef Translate = String Function(String en, String ms);

const _teal = PdfColor.fromInt(0xFF14574F);
const _ink = PdfColor.fromInt(0xFF183A36);
const _muted = PdfColor.fromInt(0xFF4D625D);
const _mint = PdfColor.fromInt(0xFFE9F2EC);
const _border = PdfColor.fromInt(0xFFCAD7CF);

String _dateTime(dynamic value) {
  final date = DateTime.tryParse('$value')?.toLocal();
  if (date == null) return '—';
  final hh = date.hour.toString().padLeft(2, '0');
  final mm = date.minute.toString().padLeft(2, '0');
  return '${dateLabel(date)} $hh:$mm';
}

String _status(Translate t, dynamic value) => switch (value) {
  'confirmed' => t('CONFIRMED', 'DISAHKAN'),
  'cancelled' => t('CANCELLED', 'DIBATALKAN'),
  'failed' => t('UNSUCCESSFUL', 'TIDAK BERJAYA'),
  _ => t('PENDING', 'DALAM PROSES'),
};

/// A printable confirmation for one flight or hotel booking.
Future<Uint8List> buildBookingPdf({
  required Json booking,
  required Translate t,
  Json? trip,
  String? optionText,
}) async {
  final regular = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
  );
  final bold = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
  );
  final flight = booking['kind'] == 'flight';
  final traveller = booking['traveller'] is Map
      ? booking['traveller'] as Map
      : null;
  final flights = ((trip?['flights'] ?? const []) as List).cast<Map>();
  final hotels = ((trip?['accommodations'] ?? const []) as List).cast<Map>();

  pw.Widget label(String text) => pw.Text(
    text.toUpperCase(),
    style: pw.TextStyle(fontSize: 8, color: _muted, letterSpacing: 0.6),
  );

  pw.Widget field(String name, String value) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 10),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        label(name),
        pw.SizedBox(height: 2),
        pw.Text(value, style: pw.TextStyle(fontSize: 11, font: bold)),
      ],
    ),
  );

  pw.Widget section(String title, List<pw.Widget> children) => pw.Container(
    width: double.infinity,
    margin: const pw.EdgeInsets.only(bottom: 14),
    padding: const pw.EdgeInsets.all(14),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: _border),
      borderRadius: pw.BorderRadius.circular(6),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(fontSize: 13, font: bold, color: _teal),
        ),
        pw.SizedBox(height: 10),
        ...children,
      ],
    ),
  );

  pw.Widget grid(List<pw.Widget> cells) {
    final rows = <pw.TableRow>[];
    for (var i = 0; i < cells.length; i += 2) {
      rows.add(
        pw.TableRow(
          children: [
            cells[i],
            i + 1 < cells.length ? cells[i + 1] : pw.SizedBox(),
          ],
        ),
      );
    }
    return pw.Table(children: rows);
  }

  final details = <pw.Widget>[];
  if (flight) {
    for (final f in flights) {
      details.add(
        grid([
          field(
            t('Airline', 'Syarikat penerbangan'),
            '${f['airline_name'] ?? '—'}',
          ),
          field(
            t('Flight number', 'Nombor penerbangan'),
            '${f['flight_number'] ?? '—'}',
          ),
        ]),
      );
      if (optionText != null && optionText.isNotEmpty) {
        details.add(
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 10),
            child: pw.Text(optionText, style: const pw.TextStyle(fontSize: 10)),
          ),
        );
      }
      final legs = ((f['itineraries'] ?? const []) as List).cast<Map>();
      details.add(
        pw.TableHelper.fromTextArray(
          headerStyle: pw.TextStyle(
            font: bold,
            fontSize: 9,
            color: PdfColors.white,
          ),
          headerDecoration: const pw.BoxDecoration(color: _teal),
          cellStyle: const pw.TextStyle(fontSize: 9),
          cellPadding: const pw.EdgeInsets.all(6),
          border: pw.TableBorder.all(color: _border, width: 0.5),
          headers: [
            t('Journey', 'Perjalanan'),
            t('From', 'Dari'),
            t('Departs', 'Berlepas'),
            t('To', 'Ke'),
            t('Arrives', 'Tiba'),
          ],
          data: [
            for (var i = 0; i < legs.length; i++)
              for (final s
                  in ((legs[i]['segments'] ?? const []) as List).cast<Map>())
                [
                  i == 0 ? t('Outbound', 'Pergi') : t('Return', 'Pulang'),
                  '${s['departure']?['iataCode'] ?? '—'}',
                  _dateTime(s['departure']?['at']),
                  '${s['arrival']?['iataCode'] ?? '—'}',
                  _dateTime(s['arrival']?['at']),
                ],
          ],
        ),
      );
      details.add(pw.SizedBox(height: 6));
      details.add(
        pw.Text(
          t(
            'All times are local to the airport. Please arrive at the airport at least 2 hours before departure with a valid passport or identity document.',
            'Semua masa ialah waktu tempatan lapangan terbang. Sila tiba sekurang-kurangnya 2 jam sebelum berlepas dengan pasport atau dokumen pengenalan yang sah.',
          ),
          style: const pw.TextStyle(fontSize: 8, color: _muted),
        ),
      );
    }
  } else {
    for (final h in hotels) {
      details.add(
        grid([
          field(t('Hotel', 'Hotel'), '${h['name'] ?? '—'}'),
          field(t('City', 'Bandar'), '${trip?['destination'] ?? '—'}'),
          field(t('Check-in', 'Daftar masuk'), dateLabel(h['check_in_date'])),
          field(
            t('Check-out', 'Daftar keluar'),
            dateLabel(h['check_out_date']),
          ),
        ]),
      );
      if (optionText != null && optionText.isNotEmpty) {
        details.add(
          pw.Text(optionText, style: const pw.TextStyle(fontSize: 10)),
        );
        details.add(pw.SizedBox(height: 6));
      }
      details.add(
        pw.Text(
          t(
            'Please present this confirmation and a valid identity document at check-in.',
            'Sila tunjukkan pengesahan ini dan dokumen pengenalan yang sah semasa daftar masuk.',
          ),
          style: const pw.TextStyle(fontSize: 8, color: _muted),
        ),
      );
    }
  }

  final doc = pw.Document(
    title: '${t('Booking', 'Tempahan')} ${booking['booking_reference'] ?? ''}',
    author: 'ASEAN Go Travel',
  );
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      theme: pw.ThemeData.withFont(base: regular, bold: bold),
      footer: (ctx) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            '${t('Printed', 'Dicetak')} ${_dateTime(DateTime.now())}',
            style: const pw.TextStyle(fontSize: 8, color: _muted),
          ),
          pw.Text(
            '${ctx.pageNumber} / ${ctx.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: _muted),
          ),
        ],
      ),
      build: (ctx) => [
        pw.Container(
          padding: const pw.EdgeInsets.all(18),
          decoration: pw.BoxDecoration(
            color: _teal,
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'ASEAN Go Travel',
                    style: pw.TextStyle(
                      font: bold,
                      fontSize: 18,
                      color: PdfColors.white,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    flight
                        ? t(
                            'Flight booking confirmation',
                            'Pengesahan tempahan penerbangan',
                          )
                        : t(
                            'Hotel booking confirmation',
                            'Pengesahan tempahan hotel',
                          ),
                    style: const pw.TextStyle(
                      fontSize: 11,
                      color: PdfColors.white,
                    ),
                  ),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    t('Booking reference', 'Rujukan tempahan'),
                    style: const pw.TextStyle(
                      fontSize: 8,
                      color: PdfColors.white,
                    ),
                  ),
                  pw.Text(
                    '${booking['booking_reference'] ?? '—'}',
                    style: pw.TextStyle(
                      font: bold,
                      fontSize: 16,
                      color: PdfColors.white,
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: pw.BoxDecoration(
                      color: _mint,
                      borderRadius: pw.BorderRadius.circular(4),
                    ),
                    child: pw.Text(
                      _status(t, booking['status']),
                      style: pw.TextStyle(font: bold, fontSize: 9, color: _ink),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 18),
        section(t('Traveller', 'Pengembara'), [
          grid([
            field(t('Name', 'Nama'), '${traveller?['name'] ?? '—'}'),
            field(t('Email', 'E-mel'), '${traveller?['email'] ?? '—'}'),
            field(
              t('Phone', 'Telefon'),
              '${traveller?['phone_number'] ?? '—'}',
            ),
            field(
              t('Trip', 'Perjalanan'),
              trip == null
                  ? '—'
                  : '${trip['origin']} – ${trip['destination']} (${trip['destination_code']})',
            ),
          ]),
        ]),
        section(
          flight
              ? t('Flight details', 'Butiran penerbangan')
              : t('Stay details', 'Butiran penginapan'),
          details.isEmpty
              ? [
                  pw.Text(
                    t('Details not available.', 'Butiran tidak tersedia.'),
                  ),
                ]
              : details,
        ),
        section(t('Payment', 'Pembayaran'), [
          grid([
            field(
              t('Total paid', 'Jumlah dibayar'),
              '${booking['currency'] ?? 'MYR'} ${booking['amount'] ?? '0.00'}',
            ),
            field(
              t('Booked on', 'Ditempah pada'),
              _dateTime(booking['confirmed_at'] ?? booking['created_at']),
            ),
            if (booking['cancelled_at'] != null)
              field(
                t('Cancelled on', 'Dibatalkan pada'),
                _dateTime(booking['cancelled_at']),
              ),
            if (booking['refund'] is Map)
              field(
                t('Refund', 'Bayaran balik'),
                '${booking['refund']['currency'] ?? ''} ${booking['refund']['amount']}',
              ),
          ]),
        ]),
        pw.SizedBox(height: 4),
        pw.Text(
          '${t('Booking ID', 'ID tempahan')}: ${booking['id']}',
          style: const pw.TextStyle(fontSize: 8, color: _muted),
        ),
      ],
    ),
  );
  return doc.save();
}
