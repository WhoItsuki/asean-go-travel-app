import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/app_state.dart';
import '../ui/city_image.dart';
import '../ui/currency.dart';
import '../ui/highlight.dart';
import '../ui/design.dart';
import 'bookings.dart';
import 'preferences.dart';

class PlanTripScreen extends StatefulWidget {
  const PlanTripScreen({super.key, this.initialDestination});
  final String? initialDestination;
  @override
  State<PlanTripScreen> createState() => _PlanTripScreenState();
}

class _PlanTripScreenState extends State<PlanTripScreen> {
  final form = GlobalKey<FormState>();
  final budget = TextEditingController(text: '3000.00');
  Future<List<Json>>? cities;
  late String origin = widget.initialDestination == 'KUL' ? 'PEN' : 'KUL';
  late String destination = widget.initialDestination ?? 'BKK';
  DateTime? start;
  DateTime? end;
  bool busy = false;
  bool uncertain = false;
  String? error;
  Json? preferences;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    cities ??= context.app.repository.destinations();
    // Start from the preferences used last time.
    preferences ??= copyPreferences(context.app.user?['travel_preferences']);
  }

  Future<void> editPreferences() async {
    final result = await Navigator.push<Json>(
      context,
      MaterialPageRoute(
        builder: (_) => PreferencesScreen(initial: preferences),
      ),
    );
    if (result != null && mounted) setState(() => preferences = result);
  }

  @override
  void dispose() {
    budget.dispose();
    super.dispose();
  }

  Future<void> pick(bool departure) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final first = departure
        ? today
        : (start ?? today).add(const Duration(days: 1));
    final last = departure
        ? today.add(const Duration(days: 330))
        : (start ?? today).add(const Duration(days: 13));
    final current = departure ? start : end;
    final value = await showDatePicker(
      context: context,
      initialDate:
          current == null || current.isBefore(first) || current.isAfter(last)
          ? first
          : current,
      firstDate: first,
      lastDate: last,
      helpText: departure
          ? context.t('Departure date', 'Tarikh pergi')
          : context.t('Return date', 'Tarikh pulang'),
      cancelText: context.t('Go back', 'Kembali'),
      confirmText: context.t('Choose date', 'Pilih tarikh'),
    );
    if (value != null && mounted) {
      setState(() {
        if (departure) {
          start = value;
          if (end != null &&
              (!end!.isAfter(value) || end!.difference(value).inDays > 13)) {
            end = null;
          }
        } else {
          end = value;
        }
      });
    }
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    if (start == null || end == null) {
      setState(
        () => error = context.t(
          'Choose both your departure and return dates.',
          'Pilih tarikh pergi dan pulang.',
        ),
      );
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final result = await context.app.repository.generateTrip({
        'origin': origin,
        'destination_code': destination,
        'start_date': isoDate(start!),
        'end_date': isoDate(end!),
        'max_budget': budget.text.trim(),
        'preferences': preferences,
      });
      if (!mounted) return;
      setState(() => busy = false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => TripDetailScreen(initial: result)),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          uncertain = e is ApiException && e.outcomeMayBeUnknown;
          error = uncertain
              ? context.t(
                  'We could not receive the result. A plan may already have been saved. Check My trips before creating another.',
                  'Keputusan tidak dapat diterima. Pelan mungkin telah disimpan. Semak Pelan saya sebelum mencipta pelan lain.',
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
        title: Text(context.t('Plan a trip', 'Rancang perjalanan')),
        automaticallyImplyLeading: !busy,
      ),
      body: PageBody(
        children: [
          Heading(
            context.t(
              'Your journey, your pace',
              'Perjalanan mengikut rentak anda',
            ),
            context.t(
              'One traveller, one room. We’ll keep your estimated total below your budget.',
              'Seorang pengembara, satu bilik. Anggaran jumlah akan di bawah bajet anda.',
            ),
          ),
          if (error != null) Notice(error!, error: true),
          if (busy)
            SurfaceCard(
              color: Palette.mint,
              child: Semantics(
                liveRegion: true,
                child: Column(
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 20),
                    Text(
                      context.t(
                        'Preparing your travel plan…',
                        'Sedang menyediakan pelan anda…',
                      ),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.t(
                        'Checking flights, hotels and your budget. This can take a few minutes. Please keep this screen open.',
                        'Menyemak penerbangan, hotel dan bajet anda. Ini mungkin mengambil beberapa minit. Sila kekalkan skrin ini.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          AsyncContent<List<Json>>(
            future: cities!,
            retry: () =>
                setState(() => cities = context.app.repository.destinations()),
            builder: (options) => Form(
              key: form,
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: origin,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: context.t('Travelling from', 'Bertolak dari'),
                    ),
                    items: options
                        .map(
                          (c) => DropdownMenuItem(
                            value: c['code'] as String,
                            child: Text('${c['name']} (${c['code']})'),
                          ),
                        )
                        .toList(),
                    onChanged: busy ? null : (v) => setState(() => origin = v!),
                    validator: (_) => origin == destination
                        ? context.t(
                            'Choose two different cities.',
                            'Pilih dua bandar berbeza.',
                          )
                        : null,
                  ),
                  const SizedBox(height: 14),
                  SwitchingCityImage(
                    origin,
                    name: cityName(options, origin),
                    height: 120,
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: destination,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: context.t('Travelling to', 'Destinasi'),
                    ),
                    items: options
                        .map(
                          (c) => DropdownMenuItem(
                            value: c['code'] as String,
                            child: Text('${c['name']} (${c['code']})'),
                          ),
                        )
                        .toList(),
                    onChanged: busy
                        ? null
                        : (v) => setState(() => destination = v!),
                  ),
                  const SizedBox(height: 14),
                  SwitchingCityImage(
                    destination,
                    name: cityName(options, destination),
                  ),
                  CurrencyCard(
                    place: cityName(options, destination) ?? destination,
                    local: cityCurrency(options, destination),
                    home: cityCurrency(options, origin),
                    compact: true,
                  ),
                  const SizedBox(height: 8),
                  ActionButton(
                    start == null
                        ? context.t(
                            'Choose departure date',
                            'Pilih tarikh pergi',
                          )
                        : '${context.t('Departure', 'Pergi')}: ${dateLabel(start)}',
                    onPressed: busy ? null : () => pick(true),
                    secondary: true,
                    icon: Icons.calendar_today_outlined,
                  ),
                  ActionButton(
                    end == null
                        ? context.t('Choose return date', 'Pilih tarikh pulang')
                        : '${context.t('Return', 'Pulang')}: ${dateLabel(end)}',
                    onPressed: busy || start == null ? null : () => pick(false),
                    secondary: true,
                    icon: Icons.event_outlined,
                  ),
                  Text(
                    context.t(
                      'Trips can be 2–14 calendar days. Dates use day/month/year.',
                      'Perjalanan boleh berlangsung 2–14 hari. Tarikh menggunakan hari/bulan/tahun.',
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 22),
                  TextFormField(
                    controller: budget,
                    enabled: !busy,
                    onChanged: (_) => setState(() {}),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: context.t(
                        'Total budget (RM)',
                        'Jumlah bajet (RM)',
                      ),
                      prefixText: 'RM ',
                      helperText: context.t(
                        'Includes travel, meals and daily allowances.',
                        'Termasuk perjalanan, makanan dan peruntukan harian.',
                      ),
                      helperMaxLines: 3,
                    ),
                    validator: (v) =>
                        v == null ||
                            !RegExp(
                              r'^\d{1,8}(\.\d{1,2})?$',
                            ).hasMatch(v.trim()) ||
                            (double.tryParse(v) ?? 0) <= 0
                        ? context.t(
                            'Enter a positive amount, such as 3000.00.',
                            'Masukkan jumlah positif, seperti 3000.00.',
                          )
                        : null,
                  ),
                  if (localMoney(
                        budget.text.trim(),
                        cityCurrency(options, destination),
                      )
                      case final local?)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          context.t(
                            '$local in ${cityName(options, destination) ?? destination}',
                            '$local di ${cityName(options, destination) ?? destination}',
                          ),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ),
                  const SizedBox(height: 28),
                  SurfaceCard(
                    color: Palette.mint,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.t(
                            'Your preferences (optional)',
                            'Pilihan anda (tidak wajib)',
                          ),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          preferencesSummary(
                            context,
                            preferences ?? defaultPreferences(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ActionButton(
                          context.t(
                            'Choose flight time, hotel and pace',
                            'Pilih waktu terbang, hotel dan rentak',
                          ),
                          onPressed: busy ? null : editPreferences,
                          secondary: true,
                          icon: Icons.tune_rounded,
                        ),
                      ],
                    ),
                  ),
                  if (uncertain)
                    ActionButton(
                      context.t('Back to my trips', 'Kembali ke pelan saya'),
                      onPressed: () => Navigator.pop(context),
                      secondary: true,
                      icon: Icons.luggage_outlined,
                    ),
                  ActionButton(
                    context.t(
                      'Create my travel plan',
                      'Cipta pelan perjalanan saya',
                    ),
                    onPressed: busy || uncertain ? null : submit,
                    busy: busy,
                    icon: Icons.auto_awesome_outlined,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    ),
  );
}

String? cityName(List<Json> cities, String code) {
  for (final city in cities) {
    if (city['code'] == code) return '${city['name']}';
  }
  return null;
}

class TripTile extends StatelessWidget {
  const TripTile({super.key, required this.trip, required this.onReturn});
  final Json trip;
  final VoidCallback onReturn;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CityImage(
          '${trip['destination_code']}',
          name: '${trip['destination']}',
          height: 120,
        ),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Icon(Icons.location_on_outlined, color: Palette.teal),
            Text(
              '${trip['destination']}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            StatusPill('${trip['status']}'),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          '${dateLabel(trip['start_date'])} — ${dateLabel(trip['end_date'])}',
        ),
        const SizedBox(height: 8),
        Text(
          moneyWithLocal(trip['total_estimated_cost'], trip['local_currency']),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        ActionButton(
          context.t('View trip', 'Lihat pelan'),
          secondary: true,
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TripDetailScreen(initial: trip),
              ),
            );
            onReturn();
          },
        ),
      ],
    ),
  );
}

class TripListScreen extends StatefulWidget {
  const TripListScreen({super.key});
  @override
  State<TripListScreen> createState() => _TripListScreenState();
}

class _TripListScreenState extends State<TripListScreen> {
  Future<Json>? future;
  int page = 1;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    future ??= context.app.repository.trips();
  }

  void reload() =>
      setState(() => future = context.app.repository.trips(page: page));
  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      Heading(
        context.t('My trips', 'Pelan saya'),
        context.t(
          'Your plans, together in one place.',
          'Semua pelan anda di satu tempat.',
        ),
      ),
      ActionButton(
        context.t('Plan another trip', 'Rancang perjalanan baharu'),
        icon: Icons.add_rounded,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PlanTripScreen()),
          );
          if (mounted) reload();
        },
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
                    'No trips here yet. Choose “Plan another trip” to get started.',
                    'Belum ada pelan. Pilih “Rancang perjalanan baharu” untuk bermula.',
                  ),
                ),
              ...records.map((trip) => TripTile(trip: trip, onReturn: reload)),
              PageControls(
                page: page,
                previous: data['links']?['prev'] != null
                    ? () {
                        page--;
                        reload();
                      }
                    : null,
                next: data['links']?['next'] != null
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
        context.t('Refresh my trips', 'Muat semula pelan saya'),
        onPressed: reload,
        secondary: true,
        icon: Icons.refresh_rounded,
      ),
    ],
  );
}

class PageControls extends StatelessWidget {
  const PageControls({super.key, required this.page, this.previous, this.next});
  final int page;
  final VoidCallback? previous;
  final VoidCallback? next;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(context.t('Page $page', 'Halaman $page')),
      const SizedBox(height: 12),
      if (previous != null)
        ActionButton(
          context.t('Previous page', 'Halaman sebelumnya'),
          onPressed: previous,
          secondary: true,
          icon: Icons.chevron_left,
        ),
      if (next != null)
        ActionButton(
          context.t('Next page', 'Halaman seterusnya'),
          onPressed: next,
          secondary: true,
          icon: Icons.chevron_right,
        ),
    ],
  );
}

class TripDetailScreen extends StatefulWidget {
  const TripDetailScreen({super.key, required this.initial});
  final Json initial;
  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  late Json trip = widget.initial;
  bool busy = false;
  String? error;
  String? success;
  Future<void> act(Future<Json> Function() operation) async {
    setState(() {
      busy = true;
      error = null;
      success = null;
    });
    try {
      final result = await operation();
      if (mounted) {
        setState(() {
          trip = result;
          success = context.t(
            'Your plan has been updated.',
            'Pelan anda telah dikemas kini.',
          );
        });
      }
    } catch (e) {
      if (mounted) setState(() => error = friendlyError(context, e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> book(String kind) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GuestDetailsScreen(trip: trip, kind: kind),
      ),
    );
    if (mounted) {
      await act(() => context.app.repository.trip(trip['id'] as int));
    }
  }

  Future<void> change(String kind) async {
    final updated = await Navigator.push<Json>(
      context,
      MaterialPageRoute(
        builder: (_) => ChooseOptionScreen(trip: trip, kind: kind),
      ),
    );
    if (updated != null && mounted) {
      setState(() {
        trip = updated;
        error = null;
        success = kind == 'flight'
            ? context.t(
                'Your flight has been changed.',
                'Penerbangan anda telah ditukar.',
              )
            : context.t(
                'Your hotel has been changed.',
                'Hotel anda telah ditukar.',
              );
      });
    }
  }

  bool active(String kind) => ((trip['bookings'] ?? []) as List).any(
    (b) =>
        b['kind'] == kind &&
        [
          'processing',
          'confirmed',
          'unknown',
          'cancelling',
          'cancel_unknown',
        ].contains(b['status']),
  );
  @override
  Widget build(BuildContext context) {
    final costs = (trip['cost_breakdown'] as Json?) ?? {};
    final weather = (trip['weather'] as Json?) ?? {};
    final eligible =
        ['local-sandbox', 'duffel-test'].contains(trip['data_source']) &&
        trip['status'] != 'cancelled' &&
        !(DateTime.tryParse('${trip['start_date']}') ?? DateTime(2000))
            .isBefore(DateUtils.dateOnly(DateTime.now()));
    final canChange =
        eligible && ((trip['selection'] as Map?)?['can_change'] == true);
    final flights = ((trip['flights'] ?? []) as List).cast<Json>();
    final hotels = ((trip['accommodations'] ?? []) as List).cast<Json>();
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('Trip overview', 'Ringkasan pelan')),
      ),
      body: PageBody(
        children: [
          CityImage(
            '${trip['destination_code']}',
            name: '${trip['destination']}',
            height: 200,
          ),
          Heading(
            '${trip['destination']}',
            '${trip['origin']} — ${trip['destination_code']}\n${dateLabel(trip['start_date'])} — ${dateLabel(trip['end_date'])}',
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: StatusPill('${trip['status']}'),
          ),
          const SizedBox(height: 22),
          if (error != null) Notice(error!, error: true),
          if (success != null) Notice(success!),
          SurfaceCard(
            color: Palette.teal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t('Estimated total', 'Anggaran jumlah'),
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  money(trip['total_estimated_cost']),
                  style: Theme.of(
                    context,
                  ).textTheme.headlineMedium!.copyWith(color: Colors.white),
                ),
                if (localMoney(
                      trip['total_estimated_cost'],
                      trip['local_currency'],
                    )
                    case final local?)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '$local ${context.t('in ${trip['destination']}', 'di ${trip['destination']}')}',
                      style: const TextStyle(
                        color: Palette.gold,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  '${context.t('Your budget', 'Bajet anda')}: ${money(trip['max_budget'])}',
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                ),
                const SizedBox(height: 10),
                Text(
                  context.t(
                    'This is a plan estimate. Booking prices are checked again before confirmation.',
                    'Ini anggaran pelan. Harga tempahan disemak semula sebelum pengesahan.',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t('Your budget breakdown', 'Pecahan bajet anda'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 20),
                ...costs.entries.map(
                  (entry) => Fact(
                    costLabel(context, entry.key),
                    moneyWithLocal(entry.value, trip['local_currency']),
                  ),
                ),
              ],
            ),
          ),
          CurrencyCard(
            place: '${trip['destination']}',
            local: trip['local_currency'],
            home: trip['home_currency'],
          ),
          SelectionReasonCard(trip: trip),
          for (final f in flights)
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SceneImage(
                    'flight',
                    label: context.t(
                      'Illustration of a plane taking off',
                      'Ilustrasi kapal terbang berlepas',
                    ),
                    height: 150,
                  ),
                  Text(
                    context.t('Return flights', 'Penerbangan pergi balik'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  Fact(
                    '${f['airline_name']}',
                    '${f['flight_number']} · ${moneyWithLocal(f['price'], trip['local_currency'])}',
                  ),
                  if (f['option'] is Map)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Text(
                        optionDetails(context, 'flight', f['option'] as Map),
                      ),
                    ),
                  ...((f['itineraries'] ?? []) as List).asMap().entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.key == 0
                                ? context.t('Outbound', 'Pergi')
                                : context.t('Return', 'Pulang'),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          ...((entry.value['segments'] ?? []) as List).map(
                            (s) => Text(
                              '${s['departure']?['iataCode']} — ${s['arrival']?['iataCode']}\n${dateTimeLabel(s['departure']?['at'])} — ${timeLabel(s['arrival']?['at'])}',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Text(
                    context.t(
                      'Flight times are local to the airport.',
                      'Masa penerbangan ialah waktu tempatan lapangan terbang.',
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 18),
                  if (active('flight'))
                    Notice(
                      context.t(
                        'A flight booking is already active. Check Bookings for its status.',
                        'Tempahan penerbangan sudah aktif. Semak status dalam Tempahan.',
                      ),
                    )
                  else if (eligible) ...[
                    ActionButton(
                      context.t('Book this flight', 'Tempah penerbangan ini'),
                      onPressed: busy ? null : () => book('flight'),
                    ),
                    if (canChange)
                      ActionButton(
                        context.t(
                          'Choose a different flight',
                          'Pilih penerbangan lain',
                        ),
                        onPressed: busy ? null : () => change('flight'),
                        secondary: true,
                        icon: Icons.swap_horiz_rounded,
                      ),
                  ],
                ],
              ),
            ),
          for (final h in hotels)
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SceneImage(
                    'hotel',
                    label: context.t(
                      'Illustration of a hotel with a pool',
                      'Ilustrasi hotel dengan kolam renang',
                    ),
                    height: 150,
                  ),
                  Text(
                    context.t('Your stay', 'Penginapan anda'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  Fact(
                    '${h['name']}',
                    moneyWithLocal(h['price'], trip['local_currency']),
                  ),
                  if (h['option'] is Map)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Text(
                        optionDetails(context, 'hotel', h['option'] as Map),
                      ),
                    ),
                  Fact(
                    context.t('Check-in / check-out', 'Daftar masuk / keluar'),
                    '${dateLabel(h['check_in_date'])} — ${dateLabel(h['check_out_date'])}',
                  ),
                  Text(
                    context.t(
                      'Accessibility has not been verified.',
                      'Aksesibiliti belum disahkan.',
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (active('hotel'))
                    Notice(
                      context.t(
                        'A hotel booking is already active. Check Bookings for its status.',
                        'Tempahan hotel sudah aktif. Semak status dalam Tempahan.',
                      ),
                    )
                  else if (eligible) ...[
                    ActionButton(
                      context.t('Book this hotel', 'Tempah hotel ini'),
                      onPressed: busy ? null : () => book('hotel'),
                    ),
                    if (canChange)
                      ActionButton(
                        context.t(
                          'Choose a different hotel',
                          'Pilih hotel lain',
                        ),
                        onPressed: busy ? null : () => change('hotel'),
                        secondary: true,
                        icon: Icons.swap_horiz_rounded,
                      ),
                  ],
                ],
              ),
            ),
          RestaurantsCard(trip: trip),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t('Weather & preparation', 'Cuaca & persediaan'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                WeatherBadges(weather: weather),
                HighlightedText(
                  '${weather['summary'] ?? context.t('Forecast not available. Check again closer to departure.', 'Ramalan belum tersedia. Semak semula apabila tarikh semakin hampir.')}',
                ),
                ...((weather['tips'] ?? []) as List).map(
                  (tip) => Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: HighlightedText(
                      '• $tip',
                      names: const [
                        'Hot weather',
                        'Cuaca panas',
                        'Rain is likely',
                        'Hujan mungkin berlaku',
                        'umbrella',
                        'payung',
                        'drink water',
                        'minum air',
                        'drinking water',
                        'air minuman',
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Notice(
            trip['ai_source'] == 'gemini'
                ? context.t(
                    'AI-assisted itinerary. Review suggestions for your comfort; accessibility is unverified.',
                    'Jadual dibantu AI. Semak cadangan mengikut keselesaan anda; aksesibiliti belum disahkan.',
                  )
                : context.t(
                    'Template itinerary. These suggestions were not generated by AI.',
                    'Jadual templat. Cadangan ini tidak dijana oleh AI.',
                  ),
          ),
          ActionButton(
            context.t('View daily itinerary', 'Lihat jadual harian'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ItineraryScreen(trip: trip)),
            ),
            icon: Icons.route_outlined,
          ),
          if (trip['status'] == 'draft')
            ActionButton(
              context.t('Save this plan', 'Simpan pelan ini'),
              onPressed: () =>
                  act(() => context.app.repository.saveTrip(trip['id'] as int)),
              busy: busy,
              secondary: true,
              icon: Icons.bookmark_outline,
            ),
          if (trip['status'] != 'cancelled')
            ActionButton(
              context.t('Cancel this plan', 'Batalkan pelan ini'),
              onPressed: busy
                  ? null
                  : () async {
                      if (await confirmAction(
                            context,
                            context.t(
                              'Cancel this plan?',
                              'Batalkan pelan ini?',
                            ),
                            context.t(
                              'Active bookings must be cancelled separately first. This action cancels your saved plan only.',
                              'Tempahan aktif mesti dibatalkan secara berasingan dahulu. Tindakan ini hanya membatalkan pelan anda.',
                            ),
                            context.t('Cancel plan', 'Batalkan pelan'),
                          ) &&
                          mounted) {
                        await act(
                          () => context.app.repository.cancelTrip(
                            trip['id'] as int,
                          ),
                        );
                      }
                    },
              secondary: true,
              icon: Icons.cancel_outlined,
            ),
        ],
      ),
    );
  }
}

String costLabel(BuildContext context, String key) => switch (key) {
  'flights' => context.t('Return flights', 'Penerbangan pergi balik'),
  'accommodation' => context.t('Hotel stay', 'Penginapan hotel'),
  'food_estimate' => context.t('Meals allowance', 'Peruntukan makanan'),
  'activities_estimate' => context.t(
    'Activities allowance',
    'Peruntukan aktiviti',
  ),
  'local_transport_estimate' => context.t(
    'Local transport allowance',
    'Peruntukan pengangkutan tempatan',
  ),
  'contingency_estimate' => context.t(
    'Extra allowance (10%)',
    'Peruntukan tambahan (10%)',
  ),
  _ => key,
};

class ItineraryScreen extends StatelessWidget {
  const ItineraryScreen({super.key, required this.trip});
  final Json trip;
  @override
  Widget build(BuildContext context) {
    final names = tripNames(trip);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('Daily itinerary', 'Jadual harian')),
      ),
      body: PageBody(
        children: [
          Heading(
            '${trip['destination']}',
            context.t(
              'A little exploring, with time to rest.',
              'Sedikit penerokaan, dengan masa untuk berehat.',
            ),
          ),
          Notice(
            context.t(
              'Activities are suggestions. You can take breaks or skip an activity whenever you need.',
              'Aktiviti hanyalah cadangan. Anda boleh berehat atau melangkau aktiviti mengikut keperluan.',
            ),
          ),
          ...((trip['itinerary'] ?? []) as List).map(
            (day) => SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Palette.mint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${context.t('Day', 'Hari')} ${day['day']}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '${day['title']}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 18),
                  ...((day['activities'] ?? []) as List).asMap().entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: HighlightedText(
                        '${entry.key + 1}. ${entry.value}',
                        names: names,
                      ),
                    ),
                  ),
                  const Divider(),
                  ...((day['safety_tags'] ?? []) as List).map(
                    (tag) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text('• $tag'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Named places to eat in the destination, with a dish to try.
class RestaurantsCard extends StatelessWidget {
  const RestaurantsCard({super.key, required this.trip});
  final Json trip;

  @override
  Widget build(BuildContext context) {
    final places = ((trip['restaurants'] ?? const []) as List).cast<Map>();
    if (places.isEmpty) return const SizedBox.shrink();
    final malay = context.app.malay;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SceneImage(
            'food',
            label: context.t(
              'Illustration of local dishes on a banana leaf',
              'Ilustrasi hidangan tempatan di atas daun pisang',
            ),
            height: 150,
          ),
          Text(
            context.t(
              'Where to eat in ${trip['destination']}',
              'Tempat makan di ${trip['destination']}',
            ),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          for (final p in places)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.restaurant_rounded,
                      color: Palette.teal,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${p['name']}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '${malay ? p['cuisine_ms'] : p['cuisine']} · ${p['area']} · ${priceLevel(context, p['price'])}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: '${context.t('Try', 'Cuba')}: '),
                              TextSpan(
                                text: '${malay ? p['dish_ms'] : p['dish']}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Text(
            context.t(
              'Opening hours, branches and halal status can change. Please check before you go.',
              'Waktu operasi, cawangan dan status halal boleh berubah. Sila semak sebelum pergi.',
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

String priceLevel(BuildContext context, dynamic level) =>
    switch ((level as num?)?.toInt() ?? 1) {
      1 => context.t('Budget', 'Jimat'),
      2 => context.t('Mid-range', 'Sederhana'),
      _ => context.t('Special treat', 'Istimewa'),
    };

/// Big, easy-to-read weather facts: hottest day and chance of rain.
class WeatherBadges extends StatelessWidget {
  const WeatherBadges({super.key, required this.weather});
  final Json weather;

  @override
  Widget build(BuildContext context) {
    final summary = '${weather['summary'] ?? ''}';
    final hot =
        (weather['max_temperature'] as num?) ??
        num.tryParse(
          RegExp(r'(\d+(?:\.\d+)?)\s?°?\s?C').firstMatch(summary)?.group(1) ??
              '',
        );
    final rain = weather['rain_chance'] as num?;
    if (hot == null && rain == null) return const SizedBox.shrink();
    Widget badge(IconData icon, String value, String label, Color color) =>
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Palette.ink, size: 30),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Palette.ink,
                    ),
                  ),
                  Text(label, style: const TextStyle(color: Palette.ink)),
                ],
              ),
            ],
          ),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          if (hot != null)
            badge(
              Icons.wb_sunny_rounded,
              '${hot % 1 == 0 ? hot.toInt() : hot}°C',
              context.t('Hottest day', 'Hari paling panas'),
              hot >= 32 ? const Color(0xFFF6D9A8) : Palette.mint,
            ),
          if (rain != null)
            badge(
              Icons.umbrella_rounded,
              '${rain.toInt()}%',
              context.t('Chance of rain', 'Peluang hujan'),
              rain >= 60 ? const Color(0xFFD6E6F5) : Palette.mint,
            ),
        ],
      ),
    );
  }
}
