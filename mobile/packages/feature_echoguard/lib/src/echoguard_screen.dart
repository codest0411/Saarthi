import 'package:core_data/core_data.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ml/ml.dart';

import 'providers.dart';
import 'services/audio_capture_service.dart';

/// On-device acoustic vehicle health diagnostics, baseline calibration, and 2-window alerts.
class EchoGuardScreen extends ConsumerWidget {
  const EchoGuardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(echoGuardControllerProvider);
    final ctrl = ref.read(echoGuardControllerProvider.notifier);
    final consent = ref.watch(consentProvider);
    final baselineAsync = ref.watch(latestEngineBaselineProvider);
    final historyAsync = ref.watch(recentHealthEventsProvider);

    final pred = state.lastPrediction;
    final currentLabel = pred?.label ?? EchoGuardLabel.normal;
    final accent = _colorForUrgency(
      pred == null
          ? 'low'
          : (state.alertConfirmed ? currentLabel.urgency : 'low'),
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (state.alertConfirmed && pred != null)
          Card(
            color: SaarthiTheme.dangerRed.withValues(alpha: 0.12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: SaarthiTheme.dangerRed,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Confirmed Alert: ${pred.label.displayName}\n${pred.label.advice}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        GlanceCard(
          title: 'EchoGuard Acoustic Check',
          value: pred == null
              ? 'Ready to Listen'
              : '${pred.label.displayName} (${(pred.confidence * 100).round()}%)',
          subtitle: pred == null
              ? '16 kHz • 4s window • Mic ${consent.micEnabled ? "enabled" : "off"}'
              : 'Latency ${pred.latencyMs} ms (${pred.delegateUsed.name.toUpperCase()}) • Drift ${pred.baselineDrift.toStringAsFixed(2)}',
          icon: Icons.hearing_rounded,
          accentColor: accent,
          badgeText: pred == null
              ? (baselineAsync.valueOrNull != null ? 'Baseline Set' : 'No Baseline')
              : (state.alertConfirmed
                  ? pred.label.urgency.toUpperCase()
                  : 'Window ${state.streakCount}/2'),
        ),
        const SizedBox(height: 10),
        VoiceActionButton(
          label: state.isRecording
              ? 'Listening (4s window)...'
              : (consent.demoMode
                  ? 'Run Demo Engine Sound Check'
                  : 'Run 4s Engine Sound Check'),
          icon: Icons.graphic_eq_rounded,
          isActive: state.isRecording,
          onPressed: state.isRecording ? null : () => ctrl.runSingleCheck(),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: ctrl.toggleContinuousMonitor,
                icon: Icon(
                  state.isContinuous
                      ? Icons.stop_circle_outlined
                      : Icons.loop_rounded,
                ),
                label: Text(
                  state.isContinuous ? 'Stop Monitor' : '2-Window Monitor',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: state.isRecordingBaseline
                    ? null
                    : ctrl.recordHealthyBaseline,
                icon: const Icon(Icons.bookmark_add_outlined),
                label: Text(
                  state.isRecordingBaseline
                      ? 'Recording...'
                      : 'Record Baseline',
                ),
              ),
            ),
          ],
        ),
        if (consent.demoMode) ...[
          const SizedBox(height: 14),
          Text(
            'Demo Engine Audio Clips (runs exact DSP + classifier pipeline)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: DemoAudioClip.clips.map((clip) {
              final selected = state.selectedDemoAsset == clip.assetPath;
              return ChoiceChip(
                label: Text(clip.title),
                selected: selected,
                onSelected: (_) {
                  ctrl.selectDemoClip(clip.assetPath);
                  ctrl.runSingleCheck(demoAssetOverride: clip.assetPath);
                },
              );
            }).toList(),
          ),
        ],
        if (state.statusMessage != null) ...[
          const SizedBox(height: 10),
          Text(
            state.statusMessage!,
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        if (state.lastPcmSamples != null && consent.audioSampleUploadEnabled) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: state.isUploading
                ? null
                : () => ctrl.uploadLastSample(currentLabel),
            icon: const Icon(Icons.cloud_upload_outlined),
            label: Text(
              state.isUploading
                  ? 'Uploading to R2...'
                  : 'Contribute Sample (${currentLabel.displayName})',
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text(
          'Diagnostic History',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        historyAsync.when(
          data: (events) {
            if (events.isEmpty) {
              return const Text('No acoustic checks recorded yet.');
            }
            return Column(
              children: events.map((e) {
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    e.faultLabel == 'normal'
                        ? Icons.check_circle_outline
                        : Icons.error_outline,
                    color: _colorForUrgency(e.urgency),
                  ),
                  title: Text(
                    '${e.faultLabel} (${(e.confidence * 100).round()}%) • ${e.urgency.toUpperCase()}',
                  ),
                  subtitle: Text(e.advice),
                  trailing: Text('${e.latencyMs.toStringAsFixed(1)} ms'),
                );
              }).toList(),
            );
          },
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => Text('History error: $e'),
        ),
      ],
    );
  }

  Color _colorForUrgency(String urgency) {
    switch (urgency) {
      case 'high':
        return SaarthiTheme.dangerRed;
      case 'medium':
        return SaarthiTheme.warningAmber;
      default:
        return SaarthiTheme.healthyGreen;
    }
  }
}
