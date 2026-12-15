import 'package:core_data/core_data.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ml/ml.dart';

/// M1 skeleton for EchoGuard acoustic diagnostics (expanded in Milestone 3).
class EchoGuardScreen extends ConsumerWidget {
  const EchoGuardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consent = ref.watch(consentProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlanceCard(
          title: 'EchoGuard Acoustic Check',
          value: 'Normal (Baseline Pending)',
          subtitle:
              '${AudioSpectrogramConfig.sampleRateHz ~/ 1000} kHz • ${AudioSpectrogramConfig.windowSeconds}s window • Mic ${consent.micEnabled ? "enabled" : "off"}',
          icon: Icons.hearing_rounded,
          accentColor: SaarthiTheme.healthyGreen,
          badgeText: 'M3 Next',
        ),
        const SizedBox(height: 12),
        VoiceActionButton(
          label: 'Run 4s Engine Sound Check',
          icon: Icons.graphic_eq_rounded,
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'On-device log-mel + TFLite audio classifier arrives in Milestone 3.',
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Personal healthy-engine baseline recording arrives in Milestone 3.',
                ),
              ),
            );
          },
          icon: const Icon(Icons.bookmark_add_outlined),
          label: const Text('Record Healthy Engine Baseline'),
        ),
      ],
    );
  }
}
