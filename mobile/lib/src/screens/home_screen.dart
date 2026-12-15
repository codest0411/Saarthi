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
        _CockpitHeroBanner(
          netTodayInr: today.netEarnings.round(),
          costPerKm: insights.costPerKm,
          readinessScore: insights.readinessScore,
          cloudSyncEnabled: consent.cloudSyncEnabled,
        ),
        const SizedBox(height: 12),
        if (consent.demoMode) ...[
          VoiceActionButton(
            label: _runningDemo
                ? 'Running End-to-End Demo Pipeline...'
                : 'Run Full Demo Flow (All 3 Modules)',
            icon: _runningDemo
                ? Icons.hourglass_top_rounded
                : Icons.play_arrow_rounded,
            onPressed: _runningDemo ? null : _runDemo,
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
          badgeText: hasFaultAlert ? 'URGENT' : 'ACTION',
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

class _CockpitHeroBanner extends StatelessWidget {
  const _CockpitHeroBanner({
    required this.netTodayInr,
    required this.costPerKm,
    required this.readinessScore,
    required this.cloudSyncEnabled,
  });

  final int netTodayInr;
  final double costPerKm;
  final int readinessScore;
  final bool cloudSyncEnabled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF17223B),
            Color(0xFF1F2A48),
            Color(0xFF2B2133),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: SaarthiColors.marigold.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'SHIFT COCKPIT',
                style: TextStyle(
                  color: SaarthiColors.marigoldGlow,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: SaarthiColors.mintTeal.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: SaarthiColors.mintTeal.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  cloudSyncEnabled ? 'EDGE SYNC ON' : 'LOCAL OFFLINE',
                  style: const TextStyle(
                    color: SaarthiColors.mintTeal,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _HeroStat(
                  label: 'Net Today',
                  value: '₹$netTodayInr',
                  accent: SaarthiColors.chalkText,
                ),
              ),
              Expanded(
                child: _HeroStat(
                  label: 'Cost / km',
                  value: '₹${costPerKm.toStringAsFixed(1)}',
                  accent: SaarthiColors.marigoldGlow,
                ),
              ),
              Expanded(
                child: _HeroStat(
                  label: 'Readiness',
                  value: '$readinessScore%',
                  accent: SaarthiColors.mintTeal,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: SaarthiColors.slateMuted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: accent,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}
