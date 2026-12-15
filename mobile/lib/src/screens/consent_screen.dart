import 'package:core_data/core_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  late ConsentPreferences _draft;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(consentProvider);
  }

  Future<void> _saveAndContinue() async {
    final updated = _draft.copyWith(onboardingCompleted: true);
    await ref.read(consentProvider.notifier).update(updated);
    if (updated.cloudSyncEnabled) {
      // Best-effort registration; offline failures do not block app usage.
      await ref.read(deviceAuthRepositoryProvider).ensureRemoteToken();
    }
    if (mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & Offline First')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Your data stays on your phone by default.',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Saarthi runs voice ledger, engine sound checks, and bump detection locally. Enable only the sensors and optional cloud features you want.',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Microphone (EchoGuard & VaaniKhata)'),
            subtitle: const Text(
              'Processes audio locally on-device. Raw audio never leaves your phone without explicit consent.',
            ),
            value: _draft.micEnabled,
            onChanged: (v) => setState(() => _draft = _draft.copyWith(micEnabled: v)),
          ),
          SwitchListTile(
            title: const Text('Location & Motion Sensors (RoadSense)'),
            subtitle: const Text(
              'Detects potholes and rough roads. Coordinates are coarsened before optional sync.',
            ),
            value: _draft.locationEnabled,
            onChanged: (v) =>
                setState(() => _draft = _draft.copyWith(locationEnabled: v)),
          ),
          SwitchListTile(
            title: const Text('Dashboard Camera Mode (Optional)'),
            subtitle: const Text(
              'Detects potholes on-device and discards frames immediately. No faces or plates saved.',
            ),
            value: _draft.cameraEnabled,
            onChanged: (v) =>
                setState(() => _draft = _draft.copyWith(cameraEnabled: v)),
          ),
          const Divider(height: 24),
          SwitchListTile(
            title: const Text('Opt-in Anonymised Road & Fleet Sync'),
            subtitle: const Text(
              'Shares rounded road-quality events and fleet health summaries to Cloudflare.',
            ),
            value: _draft.cloudSyncEnabled,
            onChanged: (v) =>
                setState(() => _draft = _draft.copyWith(cloudSyncEnabled: v)),
          ),
          SwitchListTile(
            title: const Text('Opt-in Audio Sample Contribution'),
            subtitle: const Text(
              'Upload labelled engine snippets only when you tap upload.',
            ),
            value: _draft.audioSampleUploadEnabled,
            onChanged: (v) => setState(
              () => _draft = _draft.copyWith(audioSampleUploadEnabled: v),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saveAndContinue,
            child: const Text('Save & Open Saarthi'),
          ),
        ],
      ),
    );
  }
}
