import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/app_state.dart';
import '../ui/currency.dart';
import '../ui/highlight.dart';
import '../ui/design.dart';

/// Default preferences: nothing specific, relaxed pace.
Json defaultPreferences() => {
  'flight_time': 'any',
  'prefer_direct': false,
  'hotel_level': 'any',
  'hotel_needs': <String>[],
  'pace': 'relaxed',
  'interests': <String>[],
};

/// Copy saved preferences (from the profile or a trip) into a clean, editable map.
Json copyPreferences(Object? saved) {
  final result = defaultPreferences();
  if (saved is Map) {
    for (final key in result.keys.toList()) {
      final value = saved[key];
      if (value is List) {
        result[key] = value.map((v) => '$v').toList();
      } else if (value != null) {
        result[key] = value;
      }
    }
  }
  return result;
}

List<String> _list(Json prefs, String key) =>
    ((prefs[key] ?? const []) as List).map((v) => '$v').toList();

String prefLabel(BuildContext context, String code) => switch (code) {
  'any' => context.t('No preference', 'Tiada pilihan khusus'),
  'morning' => context.t('Morning', 'Pagi'),
  'midday' => context.t('Midday', 'Tengah hari'),
  'evening' => context.t('Evening', 'Petang / malam'),
  'budget' => context.t('Budget (lowest price)', 'Jimat (harga terendah)'),
  'standard' => context.t('Standard', 'Standard'),
  'comfort' => context.t(
    'Comfort (more space, quieter)',
    'Selesa (lebih luas, tenang)',
  ),
  'lift' => context.t('Lift available', 'Ada lif'),
  'ground_floor_rooms' => context.t('Ground-floor room', 'Bilik tingkat bawah'),
  'near_hospital' => context.t('Hospital nearby', 'Hospital berdekatan'),
  'quiet' => context.t('Quiet area', 'Kawasan tenang'),
  'near_transit' => context.t(
    'Near public transport',
    'Dekat pengangkutan awam',
  ),
  'relaxed' => context.t(
    'Relaxed: 1–2 activities a day',
    'Santai: 1–2 aktiviti sehari',
  ),
  'moderate' => context.t(
    'Moderate: up to 3 activities a day',
    'Sederhana: sehingga 3 aktiviti sehari',
  ),
  'food' => context.t('Local food', 'Makanan tempatan'),
  'culture' => context.t('Culture and history', 'Budaya dan sejarah'),
  'nature' => context.t('Parks and nature', 'Taman dan alam semula jadi'),
  'shopping' => context.t('Shopping', 'Membeli-belah'),
  'religious_sites' => context.t('Places of worship', 'Rumah ibadat'),
  _ => code,
};

/// One-line summary for the planner, e.g. "Morning flight · Comfort hotel · Relaxed".
String preferencesSummary(BuildContext context, Json prefs) {
  final parts = <String>[];
  if (prefs['flight_time'] != 'any') {
    parts.add(
      '${prefLabel(context, '${prefs['flight_time']}')} ${context.t('flight', 'penerbangan')}',
    );
  }
  if (prefs['prefer_direct'] == true) {
    parts.add(context.t('Direct flights', 'Penerbangan terus'));
  }
  if (prefs['hotel_level'] != 'any') {
    parts.add(
      '${context.t('Hotel', 'Hotel')}: ${prefLabel(context, '${prefs['hotel_level']}').split(' (').first}',
    );
  }
  for (final need in _list(prefs, 'hotel_needs')) {
    parts.add(prefLabel(context, need));
  }
  parts.add(prefLabel(context, '${prefs['pace']}').split(':').first);
  for (final interest in _list(prefs, 'interests')) {
    parts.add(prefLabel(context, interest));
  }
  return parts.join(' · ');
}

/// Large tappable row used for single and multiple choices.
class SelectTile extends StatelessWidget {
  const SelectTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.multiple = false,
  });
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool multiple;
  @override
  Widget build(BuildContext context) {
    final icon = multiple
        ? (selected
              ? Icons.check_box_rounded
              : Icons.check_box_outline_blank_rounded)
        : (selected
              ? Icons.radio_button_checked_rounded
              : Icons.radio_button_unchecked_rounded);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? Palette.mint : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: selected ? Palette.teal : Palette.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 58),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    ExcludeSemantics(child: Icon(icon, color: Palette.teal)),
                    const SizedBox(width: 14),
                    Expanded(child: Text(label)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.help, this.children);
  final String title;
  final String help;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        const SizedBox(height: 6),
        Text(help, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 16),
        ...children,
      ],
    ),
  );
}

/// Choose optional travel preferences.
/// Returns the chosen preferences, or saves them to the profile when [saveToProfile] is true.
class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({
    super.key,
    this.initial,
    this.saveToProfile = false,
  });
  final Json? initial;
  final bool saveToProfile;
  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  late Json prefs = copyPreferences(widget.initial);
  bool busy = false;
  String? error;

  void choose(String key, String value) => setState(() => prefs[key] = value);

  void toggle(String key, String value) => setState(() {
    final values = _list(prefs, key);
    if (values.contains(value)) {
      values.remove(value);
    } else {
      values.add(value);
    }
    prefs[key] = values;
  });

  Future<void> done() async {
    if (!widget.saveToProfile) {
      Navigator.pop(context, prefs);
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await context.app.updateProfile({'travel_preferences': prefs});
      if (mounted) Navigator.pop(context, prefs);
    } catch (e) {
      if (mounted) setState(() => error = friendlyError(context, e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget single(String key, List<String> values) => Column(
    children: [
      for (final value in values)
        SelectTile(
          label: prefLabel(context, value),
          selected: prefs[key] == value,
          onTap: busy ? null : () => choose(key, value),
        ),
    ],
  );

  Widget multiple(String key, List<String> values) => Column(
    children: [
      for (final value in values)
        SelectTile(
          label: prefLabel(context, value),
          selected: _list(prefs, key).contains(value),
          onTap: busy ? null : () => toggle(key, value),
          multiple: true,
        ),
    ],
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.t('Your preferences', 'Pilihan anda'))),
    body: PageBody(
      children: [
        Heading(
          context.t(
            'What suits you best?',
            'Apa yang paling sesuai untuk anda?',
          ),
          context.t(
            'All questions are optional. We use your answers to choose the flight, hotel and daily activities. Your budget always comes first.',
            'Semua soalan adalah pilihan. Jawapan anda digunakan untuk memilih penerbangan, hotel dan aktiviti harian. Bajet anda sentiasa diutamakan.',
          ),
        ),
        if (error != null) Notice(error!, error: true),
        _Section(
          context.t('Flight time', 'Waktu penerbangan'),
          context.t('When would you like to fly?', 'Bila anda mahu terbang?'),
          [
            single('flight_time', ['any', 'morning', 'midday', 'evening']),
            SelectTile(
              label: context.t(
                'Prefer direct flights (no transit)',
                'Utamakan penerbangan terus (tanpa transit)',
              ),
              selected: prefs['prefer_direct'] == true,
              onTap: busy
                  ? null
                  : () => setState(
                      () => prefs['prefer_direct'] =
                          prefs['prefer_direct'] != true,
                    ),
              multiple: true,
            ),
          ],
        ),
        _Section(
          context.t('Hotel type', 'Jenis hotel'),
          context.t('Choose one.', 'Pilih satu.'),
          [
            single('hotel_level', ['any', 'budget', 'standard', 'comfort']),
          ],
        ),
        _Section(
          context.t('Hotel needs', 'Keperluan hotel'),
          context.t(
            'Choose any that matter to you.',
            'Pilih mana-mana yang penting.',
          ),
          [
            multiple('hotel_needs', [
              'lift',
              'ground_floor_rooms',
              'near_hospital',
              'quiet',
              'near_transit',
            ]),
          ],
        ),
        _Section(
          context.t('Daily pace', 'Rentak harian'),
          context.t(
            'How busy should each day be?',
            'Sejauh mana sibuk setiap hari?',
          ),
          [
            single('pace', ['relaxed', 'moderate']),
          ],
        ),
        _Section(
          context.t('Interests', 'Minat'),
          context.t('Choose any.', 'Pilih mana-mana.'),
          [
            multiple('interests', [
              'food',
              'culture',
              'nature',
              'shopping',
              'religious_sites',
            ]),
          ],
        ),
        ActionButton(
          widget.saveToProfile
              ? context.t('Save my preferences', 'Simpan pilihan saya')
              : context.t('Use these preferences', 'Guna pilihan ini'),
          onPressed: done,
          busy: busy,
          icon: Icons.check_rounded,
        ),
        ActionButton(
          context.t('Clear all answers', 'Kosongkan semua jawapan'),
          onPressed: busy
              ? null
              : () => setState(() => prefs = defaultPreferences()),
          secondary: true,
          icon: Icons.restart_alt_rounded,
        ),
      ],
    ),
  );
}

/// Explains why this flight and hotel were chosen.
class SelectionReasonCard extends StatelessWidget {
  const SelectionReasonCard({super.key, required this.trip});
  final Json trip;
  @override
  Widget build(BuildContext context) {
    final selection = (trip['selection'] as Map?) ?? const {};
    final reason = selection['reason'];
    if (reason == null || '$reason'.isEmpty) return const SizedBox.shrink();
    final source = switch (selection['source']) {
      'gemini' => context.t(
        'Chosen by the AI assistant',
        'Dipilih oleh pembantu AI',
      ),
      'user' => context.t('Chosen by you', 'Dipilih oleh anda'),
      _ => context.t(
        'Chosen from your preferences',
        'Dipilih berdasarkan pilihan anda',
      ),
    };
    return SurfaceCard(
      color: Palette.mint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.lightbulb_outline_rounded,
            color: Palette.teal,
            size: 30,
          ),
          const SizedBox(height: 12),
          Semantics(
            header: true,
            child: Text(
              context.t('Why we chose this', 'Mengapa kami pilih ini'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 12),
          HighlightedText('$reason', names: tripNames(trip)),
          const SizedBox(height: 10),
          Text(source, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Short description of a flight or hotel option.
String optionDetails(BuildContext context, String kind, Map option) {
  if (kind == 'flight') {
    final stops = option['stops'] == 0
        ? context.t('Direct', 'Terus')
        : context.t('${option['stops']} stop', '${option['stops']} transit');
    final time = option['time_of_day'] == null
        ? ''
        : '${prefLabel(context, '${option['time_of_day']}')} · ';
    final hours = option['depart'] == null
        ? ''
        : ' · ${option['depart']}${option['arrive'] == null ? '' : ' – ${option['arrive']}'}';
    return '$time$stops$hours';
  }
  final stars = option['stars'] == null
      ? ''
      : '${option['stars']} ${context.t('stars', 'bintang')}';
  final features = ((option['features'] ?? const []) as List)
      .map((f) => prefLabel(context, '$f'))
      .join(', ');
  return [stars, features].where((part) => part.isNotEmpty).join('\n');
}

/// Lists the other flights or hotels for a plan and lets the traveller switch.
class ChooseOptionScreen extends StatefulWidget {
  const ChooseOptionScreen({super.key, required this.trip, required this.kind});
  final Json trip;
  final String kind;
  @override
  State<ChooseOptionScreen> createState() => _ChooseOptionScreenState();
}

class _ChooseOptionScreenState extends State<ChooseOptionScreen> {
  late Future<Json> options = load();
  String? busyCode;
  String? error;

  Future<Json> load() =>
      context.app.repository.tripOptions(widget.trip['id'] as int);

  bool get flight => widget.kind == 'flight';

  Future<void> choose(Json option) async {
    setState(() {
      busyCode = '${option['option_code']}';
      error = null;
    });
    try {
      final updated = await context.app.repository.changeTripOption(
        widget.trip['id'] as int,
        widget.kind,
        '${option['option_code']}',
      );
      if (mounted) Navigator.pop(context, updated);
    } catch (e) {
      if (mounted) {
        setState(() {
          error = friendlyError(context, e);
          options = load();
        });
      }
    } finally {
      if (mounted) setState(() => busyCode = null);
    }
  }

  Widget card(Json option, bool locked) {
    final selected = option['selected'] == true;
    final available = option['available'] == true;
    final fits = option['fits_budget'] == true;
    final title = flight
        ? '${option['airline_name']} · ${option['flight_number']}'
        : '${option['name']}';
    String? status;
    if (selected) {
      status = context.t('Your current choice', 'Pilihan semasa anda');
    } else if (!available) {
      status = context.t(
        'Sold out for your dates',
        'Habis dijual untuk tarikh anda',
      );
    } else if (!fits) {
      status = context.t('Over your budget', 'Melebihi bajet anda');
    } else if (option['matches_preferences'] == true) {
      status = context.t(
        'Matches your preferences',
        'Sepadan dengan pilihan anda',
      );
    }
    return SurfaceCard(
      color: selected ? Palette.mint : Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          Text(optionDetails(context, widget.kind, option)),
          const SizedBox(height: 16),
          if (option['price'] != null)
            Fact(
              flight
                  ? context.t('Return flights', 'Penerbangan pergi balik')
                  : context.t('Hotel stay', 'Penginapan hotel'),
              moneyWithLocal(option['price'], widget.trip['local_currency']),
            ),
          if (option['plan_total'] != null)
            Fact(
              context.t('New estimated total', 'Anggaran jumlah baharu'),
              moneyWithLocal(
                option['plan_total'],
                widget.trip['local_currency'],
              ),
            ),
          if (status != null) ...[
            Text(status, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
          ],
          if (!selected && available && fits && !locked)
            ActionButton(
              flight
                  ? context.t('Choose this flight', 'Pilih penerbangan ini')
                  : context.t('Choose this hotel', 'Pilih hotel ini'),
              onPressed: busyCode == null ? () => choose(option) : null,
              busy: busyCode == '${option['option_code']}',
              icon: Icons.check_rounded,
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: busyCode == null,
    child: Scaffold(
      appBar: AppBar(
        title: Text(
          flight
              ? context.t('Choose a flight', 'Pilih penerbangan')
              : context.t('Choose a hotel', 'Pilih hotel'),
        ),
      ),
      body: PageBody(
        children: [
          Heading(
            flight
                ? context.t('Other flights', 'Penerbangan lain')
                : context.t('Other hotels', 'Hotel lain'),
            context.t(
              'Same dates and route. The new total must stay below your budget.',
              'Tarikh dan laluan yang sama. Jumlah baharu mesti kekal di bawah bajet anda.',
            ),
          ),
          if (error != null) Notice(error!, error: true),
          AsyncContent<Json>(
            future: options,
            retry: () => setState(() => options = load()),
            builder: (data) {
              final group =
                  (data[flight ? 'flights' : 'hotels'] as Map?) ?? const {};
              final locked = group['locked_by_booking'] == true;
              final items = ((group['options'] ?? const []) as List)
                  .cast<Json>();
              return Column(
                children: [
                  if (locked)
                    Notice(
                      context.t(
                        'This part of your trip is already booked. Cancel that booking first to choose another option.',
                        'Bahagian ini sudah ditempah. Batalkan tempahan itu dahulu untuk memilih pilihan lain.',
                      ),
                    ),
                  for (final option in items) card(option, locked),
                ],
              );
            },
          ),
        ],
      ),
    ),
  );
}
