import 'package:core_data/core_data.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Driver cockpit home screen combining VaaniKhata, EchoGuard, and RoadSense signals.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayLedgerSummaryProvider).valueOrNull ??
        const LedgerSummarySnapshot();
    final latestHealth = ref.watch(latestHealthEventProvider).valueOrNull;
    final baseline = ref.watch(latestEngineBaselineProvider).valueOrNull;
    final wear =
        ref.watch(roadWearSummaryProvider).valueOrNull ?? const RoadWearSummary();

    final hasFaultAlert =
        latestHealth != null && latestHealth.faultLabel != 'normal';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlanceCard(
          title: 'Next Recommended Action',
          value: hasFaultAlert
              ? 'Inspect ${latestHealth.faultLabel} (${latestHealth.urgency.toUpperCase()})'
              : (today.pendingUdhaar > 0
                  ? 'Follow up ₹${today.pendingUdhaar.round()} pending udhaar'
                  : 'Log today’s fuel & trips by voice'),
          subtitle: hasFaultAlert
              ? latestHealth.advice
              : 'Tap to open VaaniKhata in Hindi, Marathi, Kannada, or English',
          icon: hasFaultAlert
              ? Icons.warning_amber_rounded
              : Icons.bolt_rounded,
          accentColor: hasFaultAlert
              ? SaarthiTheme.dangerRed
              : SaarthiTheme.saffronPrimary,
          badgeText: hasFaultAlert ? 'Urgent' : 'Action',
          onTap: () =>
              context.go(hasFaultAlert ? '/echoguard' : '/vaanikhata'),
        ),
        GlanceCard(
          title: 'Today’s Earnings & Cost/km',
          value:
              '₹${today.totalIncome.round()} earned • Net ₹${today.netEarnings.round()}',
          subtitle:
              'Spent ₹${(today.totalFuel + today.totalExpense).round()} • Pending dues: ₹${today.pendingUdhaar.round()}',
          icon: Icons.account_balance_wallet_outlined,
          accentColor: SaarthiTheme.healthyGreen,
          onTap: () => context.go('/vaanikhata'),
        ),
        GlanceCard(
          title: 'Vehicle Health (EchoGuard)',
          value: latestHealth == null
              ? (baseline != null
                  ? 'Healthy Baseline Set'
                  : 'Healthy Baseline Pending')
              : '${latestHealth.faultLabel} (${(latestHealth.confidence * 100).round()}%)',
          subtitle: latestHealth == null
              ? 'Record a 4s engine check before starting shift'
              : latestHealth.advice,
          icon: Icons.verified_outlined,
          accentColor: hasFaultAlert
              ? SaarthiTheme.dangerRed
              : SaarthiTheme.tealSecondary,
          badgeText: latestHealth?.urgency.toUpperCase() ?? 'LOW',
          onTap: () => context.go('/echoguard'),
        ),
        GlanceCard(
          title: 'Road Wear Score (RoadSense)',
          value: '${wear.wearScore.round()} / 100 Wear',
          subtitle: wear.totalEvents == 0
              ? 'No rough-road impacts logged today'
              : '${wear.potholeCount} potholes • Road score ${wear.roadQualityScore.round()}/100',
          icon: Icons.route_outlined,
          accentColor: wear.wearScore > 50
              ? SaarthiTheme.dangerRed
              : SaarthiTheme.warningAmber,
          onTap: () => context.go('/roadsense'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => context.push('/perf'),
          icon: const Icon(Icons.speed_rounded),
          label: const Text('Open Diagnostics & Perf'),
        ),
      ],
    );
  }
}
