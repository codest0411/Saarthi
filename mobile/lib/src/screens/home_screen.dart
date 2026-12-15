import 'package:core_data/core_data.dart';
import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../demo/demo_runner.dart';

/// Driver cockpit home screen combining VaaniKhata, EchoGuard, RoadSense, and insights.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _runningDemo = false;

  Future<void> _runDemo() async {
    setState(() => _runningDemo = true);
    try {
      await DemoRunner.runFullDemoFlow(ref);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Demo flow complete: RoadSense, VaaniKhata & EchoGuard updated!',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _runningDemo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final consent = ref.watch(consentProvider);
    final today = ref.watch(todayLedgerSummaryProvider).valueOrNull ??
        const LedgerSummarySnapshot();
    final latestHealth = ref.watch(latestHealthEventProvider).valueOrNull;
    final baseline = ref.watch(latestEngineBaselineProvider).valueOrNull;
    final wear = ref.watch(roadWearSummaryProvider).valueOrNull ??
        const RoadWearSummary();
    final insights = ref.watch(crossModuleInsightsProvider);

    final hasFaultAlert =
        latestHealth != null && latestHealth.faultLabel != 'normal';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (consent.demoMode) ...[
          FilledButton.icon(
            onPressed: _runningDemo ? null : _runDemo,
            icon: Icon(
              _runningDemo ? Icons.hourglass_top_rounded : Icons.play_arrow_rounded,
            ),
            label: Text(
              _runningDemo
                  ? 'Running End-to-End Demo Pipeline...'
                  : 'Run Full Demo Flow (All 3 Modules)',
            ),
          ),
          const SizedBox(height: 12),
        ],
        GlanceCard(
          title: 'Next Recommended Action',
          value: insights.nextActionTitle,
          subtitle: insights.nextActionSubtitle,
          icon: hasFaultAlert
              ? Icons.warning_amber_rounded
              : Icons.bolt_rounded,
          accentColor: hasFaultAlert
              ? SaarthiTheme.dangerRed
              : SaarthiTheme.saffronPrimary,
          badgeText: hasFaultAlert ? 'Urgent' : 'Action',
          onTap: () => context.go(insights.nextActionRoute),
        ),
        GlanceCard(
          title: 'Today’s Earnings & True Cost/km',
          value:
              '₹${today.totalIncome.round()} earned • ₹${insights.costPerKm.toStringAsFixed(1)}/km',
          subtitle:
              'Net ₹${today.netEarnings.round()} (${insights.effectiveKm.toStringAsFixed(0)} km) • Dues ₹${today.pendingUdhaar.round()}',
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
          onTap: () => context.go(hasFaultAlert ? '/hub' : '/echoguard'),
        ),
        GlanceCard(
          title: 'Wear Score & Maintenance Forecast',
          value: '${insights.combinedWearScore.round()} / 100 Combined Wear',
          subtitle:
              '${insights.maintenanceForecast} • Est. ${insights.estimatedMaintenanceCostInr}',
          icon: Icons.route_outlined,
          accentColor: insights.combinedWearScore > 50
              ? SaarthiTheme.dangerRed
              : SaarthiTheme.warningAmber,
          badgeText: '${wear.potholeCount} potholes',
          onTap: () => context.go('/roadsense'),
        ),
        GlanceCard(
          title: 'Readiness & Garage Hub',
          value: 'Readiness ${insights.readinessScore}/100',
          subtitle:
              '${insights.readinessTier} • Tap for partner quotes & micro-credit',
          icon: Icons.build_circle_outlined,
          accentColor: SaarthiTheme.tealSecondary,
          onTap: () => context.go('/hub'),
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
