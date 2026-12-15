import 'package:core_data/core_data.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';
import 'services/route_advisor.dart';

/// RoadSense surface monitor, privacy-safe camera toggle, route advisor, and sync queue.
class RoadSenseScreen extends ConsumerWidget {
  const RoadSenseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(roadSenseControllerProvider);
    final ctrl = ref.read(roadSenseControllerProvider.notifier);
    final consent = ref.watch(consentProvider);
    final wear =
        ref.watch(roadWearSummaryProvider).valueOrNull ?? const RoadWearSummary();
    final eventsAsync = ref.watch(recentRoadEventsProvider);
    final routes = RouteAdvisor.compareRoutes(localWearScore: wear.wearScore);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (state.currentSpeedKmh > 10) ...[
          SafetyLockBanner(speedKmh: state.currentSpeedKmh),
          const SizedBox(height: 10),
        ],
        GlanceCard(
          title: 'RoadSense Surface Monitor',
          value:
              'Road Score ${wear.roadQualityScore.round()}/100 • Wear ${wear.wearScore.round()}',
          subtitle:
              '${wear.potholeCount} potholes • ${wear.speedBreakerCount} breakers • Queue ${wear.unsyncedCount} unsynced',
          icon: Icons.add_road_rounded,
          accentColor: wear.roadQualityScore < 60
              ? SaarthiTheme.dangerRed
              : SaarthiTheme.tealSecondary,
          badgeText: state.isSensing ? 'LIVE' : 'IDLE',
        ),
        const SizedBox(height: 10),
        VoiceActionButton(
          label: state.isSensing
              ? 'Stop Background Road Sensing'
              : (consent.demoMode
                  ? 'Replay Demo Bumpy Road Trace'
                  : 'Start Background Road Sensing'),
          icon: state.isSensing
              ? Icons.stop_rounded
              : Icons.play_circle_outline_rounded,
          isActive: state.isSensing,
          onPressed: ctrl.toggleSensing,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: ctrl.toggleCameraMode,
                icon: Icon(
                  state.isCameraActive
                      ? Icons.videocam_off_outlined
                      : Icons.videocam_outlined,
                ),
                label: Text(
                  state.isCameraActive ? 'Stop Camera' : 'Camera Mode',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: state.isSyncing ? null : ctrl.syncNow,
                icon: const Icon(Icons.cloud_sync_outlined),
                label: Text(
                  state.isSyncing
                      ? 'Syncing...'
                      : 'Sync (${wear.unsyncedCount})',
                ),
              ),
            ),
          ],
        ),
        if (consent.demoMode && !state.isSensing) ...[
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: state.isReplayingDemo ? null : ctrl.replayDemoTrace,
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Run 30s Demo IMU + GPS Trace'),
          ),
        ],
        if (state.statusMessage != null) ...[
          const SizedBox(height: 8),
          Text(
            state.statusMessage!,
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text(
          'Smoother Route Suggestion',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        ...routes.map((route) {
          return Card(
            child: ListTile(
              leading: Icon(
                route.isRecommendedSmooth
                    ? Icons.verified_rounded
                    : Icons.speed_rounded,
                color: route.isRecommendedSmooth
                    ? SaarthiTheme.healthyGreen
                    : SaarthiTheme.warningAmber,
              ),
              title: Text(route.name),
              subtitle: Text(
                route.isRecommendedSmooth
                    ? 'Smoother route is +${route.extraMinutesVsFastest} min • Saves ~${route.wearSavingsPercent}% wear'
                    : '${route.etaMinutes} min • Rougher surface',
              ),
              trailing: Chip(
                label: Text('${route.roadQualityScore.round()}/100'),
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        Text(
          'Recent Coarsened Road Events',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        eventsAsync.when(
          data: (events) {
            if (events.isEmpty) {
              return const Text('No road events detected yet.');
            }
            return Column(
              children: events.take(15).map((e) {
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    e.eventType == 'pothole'
                        ? Icons.warning_amber_rounded
                        : Icons.waves_rounded,
                    color: e.eventType == 'pothole'
                        ? SaarthiTheme.dangerRed
                        : SaarthiTheme.warningAmber,
                  ),
                  title: Text(
                    '${e.eventType} • severity ${(e.severity * 100).round()}%',
                  ),
                  subtitle: Text(
                    'Grid ${e.segmentKey} • ${e.speedKmh.round()} km/h • ${e.source}',
                  ),
                  trailing: Icon(
                    e.synced ? Icons.cloud_done_outlined : Icons.schedule,
                    size: 18,
                  ),
                );
              }).toList(),
            );
          },
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => Text('Road events error: $e'),
        ),
      ],
    );
  }
}
