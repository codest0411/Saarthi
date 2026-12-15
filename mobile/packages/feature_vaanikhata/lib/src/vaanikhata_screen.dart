import 'package:core_data/core_data.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// M1 skeleton for VaaniKhata voice ledger (expanded in Milestone 2).
class VaaniKhataScreen extends ConsumerWidget {
  const VaaniKhataScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consent = ref.watch(consentProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlanceCard(
          title: 'VaaniKhata Voice Ledger',
          value: consent.demoMode ? 'Demo Transcripts Ready' : 'Offline Ready',
          subtitle: 'Supports Hindi, Marathi, Kannada & English',
          icon: Icons.record_voice_over_rounded,
          accentColor: SaarthiTheme.saffronPrimary,
          badgeText: 'M2 Next',
        ),
        const SizedBox(height: 12),
        VoiceActionButton(
          label: 'Hold or Tap to Speak Entry',
          icon: Icons.mic_rounded,
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Voice transcription & multilingual parser arrive in Milestone 2.',
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sample Voice Commands',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                const Text('• "Aaj 450 ka fuel, Ramesh ne 200 udhaar liya"'),
                const Text('• "Suresh gave 500 cash, 120 tea and snacks"'),
                const Text('• "2000 trip earning today"'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
