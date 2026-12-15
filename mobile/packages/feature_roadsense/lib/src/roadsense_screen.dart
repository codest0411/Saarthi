import 'package:core_data/core_data.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// M1 skeleton for RoadSense pothole & road-quality tracking (expanded in Milestone 4).
class RoadSenseScreen extends ConsumerWidget {
  const RoadSenseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consent = ref.watch(consentProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlanceCard(
          title: 'RoadSense Surface Monitor',
          value: 'Road Score: 78 / 100',
          subtitle:
              'Location ${consent.locationEnabled ? "consented" : "off"} • Cloud sync ${consent.cloudSyncEnabled ? "opt-in" : "local only"}',
          icon: Icons.add_road_rounded,
          accentColor: SaarthiTheme.tealSecondary,
          badgeText: 'M4 Next',
        ),
        const SizedBox(height: 12),
        VoiceActionButton(
          label: 'Start Background Road Sensing',
          icon: Icons.play_circle_outline_rounded,
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Foreground IMU/GPS bump detection & WorkManager sync arrive in Milestone 4.',
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
