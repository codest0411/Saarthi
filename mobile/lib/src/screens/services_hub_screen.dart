import 'package:core_data/core_data.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class _GaragePartner {
  const _GaragePartner({
    required this.name,
    required this.area,
    required this.distanceKm,
    required this.eta,
    required this.partsQuoteInr,
  });

  final String name;
  final String area;
  final double distanceKm;
  final String eta;
  final int partsQuoteInr;
}

/// Business layer: EchoGuard-triggered garage quotes and credit/insurance readiness.
class ServicesHubScreen extends ConsumerStatefulWidget {
  const ServicesHubScreen({super.key});

  @override
  ConsumerState<ServicesHubScreen> createState() => _ServicesHubScreenState();
}

class _ServicesHubScreenState extends ConsumerState<ServicesHubScreen> {
  String? _bookedGarage;

  @override
  Widget build(BuildContext context) {
    final insights = ref.watch(crossModuleInsightsProvider);
    final latestHealth = ref.watch(latestHealthEventProvider).valueOrNull;
    final fault = latestHealth?.faultLabel ?? 'normal';

    final serviceTitle = switch (fault) {
      'brake_grind' => 'Brake Pad & Drum Service Quote',
      'belt_squeal' => 'Fan / Alternator Belt Replacement',
      'engine_knock' => 'Oil Flush & Injector Inspection',
      _ => 'Preventive 20-Point Shift Checkup',
    };

    final partners = switch (fault) {
      'brake_grind' => const [
          _GaragePartner(
            name: 'Nandi Auto Care (Partner)',
            area: 'Koramangala 80ft Rd',
            distanceKm: 1.4,
            eta: '45 min turnaround',
            partsQuoteInr: 1150,
          ),
          _GaragePartner(
            name: 'Shree Ganesh Motors',
            area: 'HSR Layout Sector 2',
            distanceKm: 2.8,
            eta: '60 min turnaround',
            partsQuoteInr: 1350,
          ),
        ],
      'belt_squeal' => const [
          _GaragePartner(
            name: 'Metro CNG & Auto Works',
            area: 'Indiranagar 100ft Rd',
            distanceKm: 1.9,
            eta: '30 min turnaround',
            partsQuoteInr: 650,
          ),
          _GaragePartner(
            name: 'Nandi Auto Care (Partner)',
            area: 'Koramangala 80ft Rd',
            distanceKm: 1.4,
            eta: '40 min turnaround',
            partsQuoteInr: 720,
          ),
        ],
      _ => const [
          _GaragePartner(
            name: 'Nandi Auto Care (Partner)',
            area: 'Koramangala 80ft Rd',
            distanceKm: 1.4,
            eta: '25 min checkup',
            partsQuoteInr: 550,
          ),
          _GaragePartner(
            name: 'City Fleet Hub',
            area: 'BTM Layout',
            distanceKm: 3.1,
            eta: '40 min checkup',
            partsQuoteInr: 600,
          ),
        ],
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlanceCard(
          title: 'Credit & Insurance Readiness Score',
          value: '${insights.readinessScore} / 100',
          subtitle:
              '${insights.readinessTier} • Built from Khata history, EchoGuard checks & smooth driving',
          icon: Icons.verified_user_outlined,
          accentColor: insights.readinessScore >= 75
              ? SaarthiTheme.healthyGreen
              : SaarthiTheme.saffronPrimary,
          badgeText: insights.readinessTier.split(' ').first,
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Unlocked Partner Offers (Mock Demo)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  insights.readinessScore >= 70
                      ? '• Sachet Repair Cover: ₹19/week (pre-qualified)\n• Instant Spare-Parts Micro-Credit: up to ₹10,000 at 0% for 14 days'
                      : '• Log 3+ Khata entries and 1 EchoGuard check to unlock 0% spare-parts micro-credit',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          serviceTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          'Forecast: ${insights.maintenanceForecast} (${insights.estimatedMaintenanceCostInr})',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 10),
        if (_bookedGarage != null)
          Card(
            color: SaarthiTheme.healthyGreen.withValues(alpha: 0.14),
            child: ListTile(
              leading: const Icon(
                Icons.check_circle,
                color: SaarthiTheme.healthyGreen,
              ),
              title: Text('Slot Requested: $_bookedGarage'),
              subtitle: const Text(
                'Transparent parts quote locked locally (mock partner booking).',
              ),
            ),
          ),
        ...partners.map((p) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          p.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        '₹${p.partsQuoteInr}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: SaarthiTheme.tealSecondary,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${p.area} • ${p.distanceKm} km away • ${p.eta}'),
                  const SizedBox(height: 10),
                  FilledButton.tonal(
                    onPressed: () {
                      setState(() => _bookedGarage = '${p.name} (₹${p.partsQuoteInr})');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Booking request saved for ${p.name}.'),
                        ),
                      );
                    },
                    child: const Text('Book Transparent Quote'),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
