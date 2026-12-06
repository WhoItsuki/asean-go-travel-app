import 'dart:async';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../core/api_client.dart';
import '../core/app_state.dart';
import '../core/travel_repository.dart';
import '../ui/booking_pdf.dart';
import '../ui/city_image.dart';
import '../ui/currency.dart';
import '../ui/design.dart';
import 'preferences.dart' show optionDetails;
import 'trips.dart';

String kindLabel(BuildContext context, dynamic kind) => kind == 'flight'
    ? context.t('Return flight', 'Penerbangan pergi balik')
    : context.t('Hotel stay', 'Penginapan hotel');

class GuestDetailsScreen extends StatefulWidget {
  const GuestDetailsScreen({super.key, required this.trip, required this.kind});
  final Json trip;
  final String kind;
  @override
  State<GuestDetailsScreen> createState() => _GuestDetailsScreenState();
}

class _GuestDetailsScreenState extends State<GuestDetailsScreen> {
  final form = GlobalKey<FormState>();
  final given = TextEditingController();
  final family = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  DateTime? born;
  String title = 'mr';
  String gender = 'm';
  String? error;
  bool loaded = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!loaded) {
      email.text = '${context.app.user?['email'] ?? ''}';
      loaded = true;
    }
  }

  @override
  void dispose() {
    for (final c in [given, family, email, phone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> pickBirthDate() async {
    final now = DateTime.now();
    final value = await showDatePicker(
      context: context,
      initialDate: born ?? DateTime(now.year - 65, now.month, now.day),
      firstDate: DateTime(1900, 1, 2),
      lastDate: DateTime(now.year - 18, now.month, now.day),
      initialDatePickerMode: DatePickerMode.year,
      helpText: context.t('Date of birth', 'Tarikh lahir'),
    );
    if (value != null && mounted) setState(() => born = value);
  }

  Future<void> next() async {
    if (!form.currentState!.validate()) return;
    if (born == null) {
      setState(
        () => error = context.t(
          'Choose the traveller’s date of birth.',
          'Pilih tarikh lahir pengembara.',
        ),
      );
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingReviewScreen(
          trip: widget.trip,
          kind: widget.kind,
          guest: {
            'given_name': given.text.trim(),
            'family_name': family.text.trim(),
            'born_on': isoDate(born!),
            'title': title,
            'gender': gender,
            'email': email.text.trim(),
            'phone_number': phone.text.trim(),
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.t('Traveller details', 'Maklumat pengembara')),
    ),
    body: PageBody(
      children: [
        Text(
          context.t('STEP 1 OF 2', 'LANGKAH 1 DARIPADA 2'),
          style: const TextStyle(
            color: Palette.teal,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        Heading(
          context.t('Who is travelling?', 'Siapa yang melancong?'),
          '${widget.trip['destination']} · ${kindLabel(context, widget.kind)}',
        ),
        if (error != null) Notice(error!, error: true),
        Form(
          key: form,
          child: Column(
            children: [
              TextFormField(
                controller: given,
                validator: requiredText,
                maxLength: 100,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: context.t('Given name', 'Nama pertama'),
                  helperText: context.t(
                    'Use the name on your travel document.',
                    'Gunakan nama pada dokumen perjalanan.',
                  ),
                  helperMaxLines: 3,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: family,
                validator: requiredText,
                maxLength: 100,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: context.t('Family name', 'Nama keluarga'),
                ),
              ),
              const SizedBox(height: 20),
              ActionButton(
                born == null
                    ? context.t('Choose date of birth', 'Pilih tarikh lahir')
                    : '${context.t('Date of birth', 'Tarikh lahir')}: ${dateLabel(born)}',
                onPressed: pickBirthDate,
                secondary: true,
                icon: Icons.calendar_month_outlined,
              ),
              Text(
                context.t(
                  'Travellers must be aged 18 and above.',
                  'Pengembara mesti berumur 18 tahun ke atas.',
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: title,
                decoration: InputDecoration(
                  labelText: context.t('Title', 'Gelaran'),
                ),
                items: ['mr', 'ms', 'mrs', 'miss', 'dr']
                    .map(
                      (v) => DropdownMenuItem(
                        value: v,
                        child: Text(v.toUpperCase()),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => title = v!),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: gender,
                decoration: InputDecoration(
                  labelText: context.t(
                    'Gender on travel document',
                    'Jantina pada dokumen perjalanan',
                  ),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'm',
                    child: Text(context.t('Male', 'Lelaki')),
                  ),
                  DropdownMenuItem(
                    value: 'f',
                    child: Text(context.t('Female', 'Perempuan')),
                  ),
                ],
                onChanged: (v) => setState(() => gender = v!),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: email,
                validator: emailValidator,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: context.t(
                    'Contact email',
                    'E-mel untuk dihubungi',
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: phone,
                validator: (v) =>
                    RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(v?.trim() ?? '')
                    ? null
                    : context.t(
                        'Use a country code, for example +60123456789.',
                        'Gunakan kod negara, contohnya +60123456789.',
                      ),
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: context.t(
                    'Phone with country code',
                    'Telefon dengan kod negara',
                  ),
                  hintText: '+60123456789',
                ),
              ),
              const SizedBox(height: 28),
              ActionButton(
                context.t(
                  'Review price and details',
                  'Semak harga dan maklumat',
                ),
                onPressed: next,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class BookingReviewScreen extends StatefulWidget {
  const BookingReviewScreen({
    super.key,
    required this.trip,
    required this.kind,
    required this.guest,
  });
  final Json trip;
  final String kind;
  final Json guest;
  @override
  State<BookingReviewScreen> createState() => _BookingReviewScreenState();
}

class _BookingReviewScreenState extends State<BookingReviewScreen> {
  Future<Json>? future;
  final key = TravelRepository.newIdempotencyKey();
  Timer? timer;
  bool accepted = false;
  bool busy = false;
  bool attempted = false;
  bool ambiguous = false;
  String? error;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    future ??= context.app.repository.quote(
      widget.trip['id'] as int,
      widget.kind,
    );
    timer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> submit(Json quote) async {
    if (busy || !accepted) return;
    setState(() {
      busy = true;
      error = null;
      attempted = true;
    });
    try {
      final result = await context.app.repository.confirmBooking(
        quoteId: quote['id'] as String,
        guest: widget.guest,
        idempotencyKey: key,
        testModeConfirmed: true,
      );
      if (!mounted) return;
      setState(() => busy = false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => BookingDetailScreen(initial: result, result: true),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          ambiguous = e is ApiException && e.outcomeMayBeUnknown;
          error = ambiguous
              ? context.t(
                  'We did not receive a clear result. Check Bookings before starting another booking. Retrying here uses the same request and cannot create a duplicate.',
                  'Keputusan jelas tidak diterima. Semak Tempahan sebelum memulakan tempahan lain. Cubaan semula di sini menggunakan permintaan sama dan tidak mencipta pendua.',
                )
              : friendlyError(context, e);
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: Scaffold(
      appBar: AppBar(
        title: Text(context.t('Review your booking', 'Semak tempahan anda')),
        automaticallyImplyLeading: !busy,
      ),
      body: PageBody(
        children: [
          Text(
            context.t('STEP 2 OF 2', 'LANGKAH 2 DARIPADA 2'),
            style: const TextStyle(
              color: Palette.teal,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          Heading(
            context.t('Take a moment to check', 'Semak sebelum mengesahkan'),
            context.t(
              'Nothing is booked until you confirm below.',
              'Tiada tempahan sehingga anda mengesahkan di bawah.',
            ),
          ),
          SceneImage(
            widget.kind == 'flight' ? 'flight' : 'hotel',
            label: kindLabel(context, widget.kind),
            height: 140,
          ),
          AsyncContent<Json>(
            future: future!,
            retry: () {
              if (!attempted) {
                setState(
                  () => future = context.app.repository.quote(
                    widget.trip['id'] as int,
                    widget.kind,
                  ),
                );
              }
            },
            builder: (quote) {
              final expires = DateTime.tryParse('${quote['expires_at']}');
              final seconds =
                  expires?.difference(DateTime.now()).inSeconds ?? 0;
              final expired = seconds <= 0;
              return Column(
                children: [
                  SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Fact(
                          context.t('Booking type', 'Jenis tempahan'),
                          kindLabel(context, widget.kind),
                        ),
                        Fact(
                          context.t('Destination', 'Destinasi'),
                          '${widget.trip['destination']}',
                        ),
                        Fact(
                          context.t('Travel dates', 'Tarikh perjalanan'),
                          '${dateLabel(widget.trip['start_date'])} — ${dateLabel(widget.trip['end_date'])}',
                        ),
                        Fact(
                          context.t('Traveller', 'Pengembara'),
                          '${widget.guest['given_name']} ${widget.guest['family_name']}',
                        ),
                        Fact(
                          context.t('Date of birth', 'Tarikh lahir'),
                          dateLabel(widget.guest['born_on']),
                        ),
                        Fact(
                          context.t('Contact', 'Hubungan'),
                          '${widget.guest['email']}\n${widget.guest['phone_number']}',
                        ),
                      ],
                    ),
                  ),
                  SurfaceCard(
                    color: Palette.mint,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.t(
                            'Refreshed booking price',
                            'Harga tempahan terkini',
                          ),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          money(quote['amount']),
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        if (localMoney(
                              quote['amount'],
                              widget.trip['local_currency'],
                            )
                            case final local?)
                          Text(
                            '$local ${context.t('(guide only, charged in RM)', '(panduan sahaja, dicaj dalam RM)')}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        const SizedBox(height: 18),
                        Fact(
                          context.t(
                            'Updated full-plan estimate',
                            'Anggaran keseluruhan pelan terkini',
                          ),
                          moneyWithLocal(
                            quote['plan_total'],
                            widget.trip['local_currency'],
                          ),
                        ),
                        Fact(
                          context.t('Your budget', 'Bajet anda'),
                          money(widget.trip['max_budget']),
                        ),
                        Text(
                          expired
                              ? context.t(
                                  'This quote has expired.',
                                  'Sebut harga ini telah tamat.',
                                )
                              : context.t(
                                  'Price available for ${seconds ~/ 60} min ${seconds % 60} sec. Inventory is checked at confirmation.',
                                  'Harga tersedia selama ${seconds ~/ 60} min ${seconds % 60} saat. Inventori disemak semasa pengesahan.',
                                ),
                        ),
                      ],
                    ),
                  ),
                  if (error != null) Notice(error!, error: true),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: accepted,
                    onChanged: busy || attempted
                        ? null
                        : (v) => setState(() => accepted = v ?? false),
                    title: Text(
                      context.t(
                        'I confirm the traveller details are correct and I agree to the booking and cancellation terms.',
                        'Saya mengesahkan maklumat pengembara adalah betul dan bersetuju dengan terma tempahan dan pembatalan.',
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (expired && !attempted)
                    ActionButton(
                      context.t(
                        'Get a fresh quote',
                        'Dapatkan sebut harga baharu',
                      ),
                      onPressed: () => setState(() {
                        accepted = false;
                        future = context.app.repository.quote(
                          widget.trip['id'] as int,
                          widget.kind,
                        );
                      }),
                      secondary: true,
                      icon: Icons.refresh_rounded,
                    ),
                  ActionButton(
                    attempted
                        ? context.t(
                            'Retry the same booking request',
                            'Cuba semula permintaan yang sama',
                          )
                        : context.t('Confirm booking', 'Sahkan tempahan'),
                    onPressed: accepted && (!expired || attempted)
                        ? () => submit(quote)
                        : null,
                    busy: busy,
                    icon: Icons.check_circle_outline,
                  ),
                  if (ambiguous)
                    ActionButton(
                      context.t(
                        'Check booking history',
                        'Semak sejarah tempahan',
                      ),
                      onPressed: busy
                          ? null
                          : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => Scaffold(
                                  appBar: AppBar(
                                    title: Text(
                                      context.t('Bookings', 'Tempahan'),
                                    ),
                                  ),
                                  body: const BookingListScreen(),
                                ),
                              ),
                            ),
                      secondary: true,
                      icon: Icons.receipt_long_outlined,
                    ),
                  if (!attempted || (error != null && !ambiguous))
                    ActionButton(
                      context.t(
                        attempted
                            ? 'Go back for a fresh quote'
                            : 'Edit traveller details',
                        attempted
                            ? 'Kembali untuk sebut harga baharu'
                            : 'Ubah maklumat pengembara',
                      ),
                      onPressed: busy ? null : () => Navigator.pop(context),
                      secondary: true,
                      icon: Icons.edit_outlined,
                    ),
                ],
              );
            },
          ),
        ],
      ),
    ),
  );
}

class BookingListScreen extends StatefulWidget {
  const BookingListScreen({super.key});
  @override
  State<BookingListScreen> createState() => _BookingListScreenState();
}

class _BookingListScreenState extends State<BookingListScreen> {
  Future<Json>? future;
  int page = 1;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    future ??= context.app.repository.bookings();
  }

  void reload() =>
      setState(() => future = context.app.repository.bookings(page: page));
  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      Heading(
        context.t('Your bookings', 'Tempahan anda'),
        context.t(
          'Flight and hotel bookings are shown separately.',
          'Tempahan penerbangan dan hotel dipaparkan berasingan.',
        ),
      ),
      SceneImage(
        'journey',
        label: context.t(
          'Illustration of a suitcase, passport and boarding pass',
          'Ilustrasi beg pakaian, pasport dan pas masuk',
        ),
        height: 150,
      ),
      AsyncContent<Json>(
        future: future!,
        retry: reload,
        builder: (data) {
          final records = (data['data'] as List).cast<Json>();
          return Column(
            children: [
              if (records.isEmpty)
                Notice(
                  context.t(
                    'No bookings yet. Open one of your trips to book a flight or hotel.',
                    'Belum ada tempahan. Buka salah satu pelan anda untuk menempah penerbangan atau hotel.',
                  ),
                ),
              ...records.map(
                (booking) => SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        booking['kind'] == 'flight'
                            ? Icons.flight_outlined
                            : Icons.hotel_outlined,
                        color: Palette.teal,
                        size: 30,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        kindLabel(context, booking['kind']),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 14),
                      StatusPill('${booking['status']}'),
                      const SizedBox(height: 16),
                      Fact(
                        context.t('Reference', 'Rujukan'),
                        '${booking['booking_reference'] ?? context.t('Not available yet', 'Belum tersedia')}',
                      ),
                      Fact(
                        context.t('Booking amount', 'Jumlah tempahan'),
                        money(booking['amount']),
                      ),
                      ActionButton(
                        context.t('View booking', 'Lihat tempahan'),
                        secondary: true,
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  BookingDetailScreen(initial: booking),
                            ),
                          );
                          if (mounted) reload();
                        },
                      ),
                    ],
                  ),
                ),
              ),
              PageControls(
                page: page,
                previous: data['prev_page_url'] != null
                    ? () {
                        page--;
                        reload();
                      }
                    : null,
                next: data['next_page_url'] != null
                    ? () {
                        page++;
                        reload();
                      }
                    : null,
              ),
            ],
          );
        },
      ),
      ActionButton(
        context.t('Refresh bookings', 'Muat semula tempahan'),
        onPressed: reload,
        secondary: true,
        icon: Icons.refresh_rounded,
      ),
    ],
  );
}

class BookingDetailScreen extends StatefulWidget {
  const BookingDetailScreen({
    super.key,
    required this.initial,
    this.result = false,
  });
  final Json initial;
  final bool result;
  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  late Json booking = widget.initial;
  bool busy = false;
  bool printing = false;
  String? error;

  /// Builds a PDF confirmation and opens the system print / save-as-PDF dialog.
  Future<void> printDetails() async {
    final repository = context.app.repository;
    final t = context.t;
    setState(() {
      printing = true;
      error = null;
    });
    try {
      Json? trip;
      String? option;
      try {
        trip = await repository.trip(booking['trip_plan_id'] as int);
        final list =
            (trip[booking['kind'] == 'flight' ? 'flights' : 'accommodations'] ??
                    const [])
                as List;
        if (mounted && list.isNotEmpty && list.first['option'] is Map) {
          option = optionDetails(
            context,
            '${booking['kind']}',
            list.first['option'] as Map,
          );
        }
      } catch (_) {
        // Print the booking itself even if the trip cannot be loaded.
      }
      final bytes = await buildBookingPdf(
        booking: booking,
        trip: trip,
        t: t,
        optionText: option,
      );
      await Printing.layoutPdf(
        name:
            'ASEAN-Go-Travel-${booking['booking_reference'] ?? booking['id']}',
        onLayout: (_) async => bytes,
      );
    } catch (e) {
      if (mounted) {
        setState(
          () => error = context.t(
            'The booking details could not be printed. Please try again.',
            'Maklumat tempahan tidak dapat dicetak. Sila cuba lagi.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => printing = false);
    }
  }

  Future<void> act(bool cancel) async {
    final repository = context.app.repository;
    if (cancel &&
        !await confirmAction(
          context,
          context.t('Cancel this booking?', 'Batalkan tempahan ini?'),
          context.t(
            'This cancels only this flight or hotel booking. A refund of the booking amount will be issued. Your other bookings are unchanged.',
            'Ini hanya membatalkan tempahan penerbangan atau hotel ini. Bayaran balik jumlah tempahan akan dikeluarkan. Tempahan lain tidak berubah.',
          ),
          context.t('Cancel booking', 'Batalkan tempahan'),
        )) {
      return;
    }
    if (!context.mounted) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final value = cancel
          ? await repository.cancelBooking('${booking['id']}')
          : await repository.refreshBooking('${booking['id']}');
      if (mounted) setState(() => booking = value);
    } catch (e) {
      if (mounted) setState(() => error = friendlyError(context, e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.t('Booking details', 'Maklumat tempahan')),
    ),
    body: PageBody(
      children: [
        if (widget.result)
          SurfaceCard(
            color: Palette.mint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  booking['status'] == 'confirmed'
                      ? Icons.check_circle_outline
                      : booking['status'] == 'failed'
                      ? Icons.error_outline
                      : Icons.info_outline,
                  size: 48,
                  color: booking['status'] == 'failed'
                      ? Palette.error
                      : Palette.teal,
                ),
                const SizedBox(height: 16),
                Text(
                  booking['status'] == 'confirmed'
                      ? context.t(
                          'Your booking is confirmed',
                          'Tempahan anda disahkan',
                        )
                      : booking['status'] == 'failed'
                      ? context.t(
                          'This booking was not completed',
                          'Tempahan ini tidak berjaya',
                        )
                      : context.t(
                          'Your booking needs checking',
                          'Tempahan anda perlu disemak',
                        ),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ],
            ),
          ),
        Heading(
          kindLabel(context, booking['kind']),
          context.t(
            'Keep your booking reference for your records.',
            'Simpan rujukan tempahan untuk rekod anda.',
          ),
        ),
        if (error != null) Notice(error!, error: true),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusPill('${booking['status']}'),
              const SizedBox(height: 20),
              Fact(
                context.t('Booking reference', 'Rujukan tempahan'),
                '${booking['booking_reference'] ?? '—'}',
              ),
              Fact(context.t('Amount', 'Jumlah'), money(booking['amount'])),
              Fact(
                context.t('Provider', 'Penyedia'),
                booking['provider'] == 'local-sandbox'
                    ? context.t('ASEAN Go Travel', 'ASEAN Go Travel')
                    : '${booking['provider']}',
              ),
              Fact(
                context.t('Application reference', 'Rujukan aplikasi'),
                '${booking['id']}',
              ),
              if (booking['confirmed_at'] != null)
                Fact(
                  context.t('Confirmed on', 'Disahkan pada'),
                  dateLabel(booking['confirmed_at']),
                ),
              if (booking['cancelled_at'] != null)
                Fact(
                  context.t('Cancelled on', 'Dibatalkan pada'),
                  dateLabel(booking['cancelled_at']),
                ),
              if (booking['refund'] is Map)
                Fact(
                  context.t('Refund', 'Bayaran balik'),
                  '${booking['refund']['currency'] ?? ''} ${booking['refund']['amount']}',
                ),
            ],
          ),
        ),
        if ([
          'processing',
          'unknown',
          'cancelling',
          'cancel_unknown',
        ].contains(booking['status']))
          Notice(
            context.t(
              'The outcome is not yet confirmed. Refresh this booking or ask the administrator to check it before starting another booking.',
              'Keputusan belum disahkan. Muat semula tempahan atau minta pentadbir menyemaknya sebelum memulakan tempahan lain.',
            ),
          ),
        if (['confirmed', 'cancelled'].contains(booking['status']))
          ActionButton(
            context.t('Print booking details', 'Cetak maklumat tempahan'),
            onPressed: busy ? null : printDetails,
            busy: printing,
            icon: Icons.print_outlined,
          ),
        ActionButton(
          context.t('Refresh booking status', 'Muat semula status tempahan'),
          onPressed: () => act(false),
          busy: busy,
          secondary: true,
          icon: Icons.refresh_rounded,
        ),
        if (booking['status'] == 'confirmed')
          ActionButton(
            context.t('Cancel this booking', 'Batalkan tempahan ini'),
            onPressed: busy ? null : () => act(true),
            secondary: true,
            icon: Icons.cancel_outlined,
          ),
        ActionButton(
          context.t('View linked trip', 'Lihat pelan berkaitan'),
          secondary: true,
          icon: Icons.luggage_outlined,
          onPressed: busy
              ? null
              : () async {
                  setState(() {
                    busy = true;
                    error = null;
                  });
                  try {
                    final trip = await context.app.repository.trip(
                      booking['trip_plan_id'] as int,
                    );
                    if (context.mounted) {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TripDetailScreen(initial: trip),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      setState(() => error = friendlyError(context, e));
                    }
                  } finally {
                    if (mounted) setState(() => busy = false);
                  }
                },
        ),
      ],
    ),
  );
}
