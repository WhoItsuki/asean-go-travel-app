import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/app_state.dart';
import '../ui/city_image.dart';
import '../ui/design.dart';
import 'trips.dart';
import 'bookings.dart';
import 'profile.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int selected = 0;
  @override
  Widget build(BuildContext context) {
    final labels = [
      context.t('Home', 'Utama'),
      context.t('My trips', 'Pelan saya'),
      context.t('Bookings', 'Tempahan'),
      context.t('Profile', 'Profil'),
    ];
    final icons = [
      Icons.home_outlined,
      Icons.luggage_outlined,
      Icons.confirmation_number_outlined,
      Icons.person_outline,
    ];
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.explore_rounded, color: Palette.teal),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'ASEAN Go Travel',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
      body: switch (selected) {
        0 => HomeScreen(onTrips: () => setState(() => selected = 1)),
        1 => const TripListScreen(),
        2 => const BookingListScreen(),
        _ => const ProfileScreen(),
      },
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Palette.border)),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final roomy =
                  MediaQuery.textScalerOf(context).scale(16) <= 24 &&
                  constraints.maxWidth >= 360;
              final buttons = List.generate(
                4,
                (i) => MergeSemantics(
                  child: Semantics(
                    selected: selected == i,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: selected == i
                            ? Palette.mint
                            : Colors.transparent,
                        foregroundColor: Palette.ink,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => setState(() => selected = i),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            selected == i
                                ? [
                                    Icons.home_rounded,
                                    Icons.luggage_rounded,
                                    Icons.confirmation_number_rounded,
                                    Icons.person_rounded,
                                  ][i]
                                : icons[i],
                            size: 26,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            labels[i],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
              if (roomy) {
                return Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: buttons.map((b) => Expanded(child: b)).toList(),
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.all(8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: List.generate(
                    4,
                    (i) => SizedBox(
                      width: (constraints.maxWidth - 24) / 2,
                      child: buttons[i],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onTrips});
  final VoidCallback onTrips;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<Json>? future;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    future ??= context.app.repository.trips();
  }

  void reload() => setState(() => future = context.app.repository.trips());
  Future<void> plan([String? destination]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlanTripScreen(initialDestination: destination),
      ),
    );
    if (mounted) reload();
  }

  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      Text(
        context.t('YOUR NEXT CHAPTER', 'PENGEMBARAAN SETERUSNYA'),
        style: const TextStyle(
          fontSize: 15,
          letterSpacing: 1.5,
          fontWeight: FontWeight.w700,
          color: Palette.teal,
        ),
      ),
      const SizedBox(height: 10),
      Heading(
        context.t(
          'Hello, ${context.app.user?['name'] ?? 'traveller'}.',
          'Hai, ${context.app.user?['name'] ?? 'pengembara'}.',
        ),
        context.t('Where would you like to go?', 'Ke mana anda ingin pergi?'),
      ),
      SurfaceCard(
        color: Palette.teal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SceneImage(
              'hero',
              alignment: const Alignment(0, -0.5),
              label: context.t(
                'Illustration of a plane flying between islands',
                'Ilustrasi kapal terbang di antara pulau',
              ),
              height: 170,
              bottomGap: 20,
            ),
            Text(
              context.t(
                'Discover more.\nTake it easy.',
                'Terokai lebih jauh.\nNikmati dengan santai.',
              ),
              style: Theme.of(
                context,
              ).textTheme.headlineMedium!.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 14),
            Text(
              context.t(
                'An itinerary shaped around your dates and budget, with time to rest.',
                'Jadual berdasarkan tarikh dan bajet anda, dengan masa untuk berehat.',
              ),
              style: const TextStyle(
                fontSize: 19,
                color: Colors.white,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 22),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Palette.gold,
                foregroundColor: Palette.ink,
              ),
              onPressed: plan,
              child: Text(context.t('Plan a trip', 'Rancang perjalanan')),
            ),
          ],
        ),
      ),
      Text(
        context.t('Popular destinations', 'Destinasi popular'),
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 14),
      SizedBox(
        height: 170 + 64 * MediaQuery.textScalerOf(context).scale(1),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: popularCities.length,
          separatorBuilder: (_, _) => const SizedBox(width: 14),
          itemBuilder: (context, i) {
            final (code, name, country) = popularCities[i];
            return SizedBox(
              width: 230,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => plan(code),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CityImage(code, name: name, height: 140),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: Theme.of(context).textTheme.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              country,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 22),
      SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.t(
                'A simpler way to travel',
                'Cara lebih mudah untuk melancong',
              ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Fact(
              context.t('1. Tell us your plans', '1. Beritahu pelan anda'),
              context.t(
                'Choose a city, dates and budget.',
                'Pilih bandar, tarikh dan bajet.',
              ),
            ),
            Fact(
              context.t(
                '2. Review at your own pace',
                '2. Semak mengikut keselesaan',
              ),
              context.t(
                'See your costs and daily itinerary.',
                'Lihat kos dan jadual harian.',
              ),
            ),
            Fact(
              context.t(
                '3. Keep everything together',
                '3. Simpan semuanya bersama',
              ),
              context.t(
                'Save your plan or book your flight and hotel.',
                'Simpan pelan atau tempah penerbangan dan hotel.',
              ),
            ),
          ],
        ),
      ),
      Text(
        context.t('Your recent plans', 'Pelan terkini anda'),
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 16),
      AsyncContent<Json>(
        future: future!,
        retry: reload,
        builder: (data) {
          final trips = (data['data'] as List).cast<Json>();
          return Column(
            children: trips.isEmpty
                ? [
                    Notice(
                      context.t(
                        'Your first adventure starts here. Create a plan to see it in this space.',
                        'Pengembaraan pertama anda bermula di sini. Cipta pelan untuk melihatnya di ruangan ini.',
                      ),
                    ),
                  ]
                : trips
                      .take(2)
                      .map((trip) => TripTile(trip: trip, onReturn: reload))
                      .toList(),
          );
        },
      ),
      ActionButton(
        context.t('View all my trips', 'Lihat semua pelan saya'),
        onPressed: widget.onTrips,
        secondary: true,
        icon: Icons.luggage_outlined,
      ),
    ],
  );
}

/// Supported cities shown on the home screen: (code, name, country).
const popularCities = [
  ('BKK', 'Bangkok', 'Thailand'),
  ('SIN', 'Singapore', 'Singapore'),
  ('DPS', 'Bali', 'Indonesia'),
  ('PEN', 'Penang', 'Malaysia'),
  ('CNX', 'Chiang Mai', 'Thailand'),
  ('JKT', 'Jakarta', 'Indonesia'),
  ('KUL', 'Kuala Lumpur', 'Malaysia'),
];
