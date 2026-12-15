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
    final todayAsync = ref.watch(todayLedgerSummaryProvider);
    final today = todayAsync.valueOrNull ?? const LedgerSummarySnapshot();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlanceCard(
          title: 'Next Recommended Action',
          value: today.pendingUdhaar > 0
              ? 'Follow up ₹${today.pendingUdhaar.round()} pending udhaar'
              : 'Log today’s fuel & trips by voice',
          subtitle: 'Tap to open VaaniKhata in Hindi, Marathi, Kannada, or English',
          icon: Icons.bolt_rounded,
          accentColor: SaarthiTheme.saffronPrimary,
          badgeText: 'Action',
          onTap: () => context.go('/vaanikhata'),
        ),
        GlanceCard(
          title: 'Today’s Earnings & Cost/km',
          value: '₹${today.totalIncome.round()} earned • Net ₹${today.netEarnings.round()}',
          subtitle:
              'Spent ₹${(today.totalFuel + today.totalExpense).round()} • Pending dues: ₹${today.pendingUdhaar.round()}',
          icon: Icons.account_balance_wallet_outlined,
          accentColor: SaarthiTheme.healthyGreen,
          onTap: () => context.go('/vaanikhata'),
        ),
        GlanceCard(
          title: 'Vehicle Health (EchoGuard)',
          value: 'Healthy Baseline Pending',
          subtitle: 'Record a 4s engine check before starting shift',
          icon: Icons.verified_outlined,
          accentColor: SaarthiTheme.tealSecondary,
          badgeText: 'Low Risk',
          onTap: () => context.go('/echoguard'),
        ),
        GlanceCard(
          title: 'Road Wear Score (RoadSense)',
          value: '0 / 100 Wear',
          subtitle: 'No rough-road impacts logged today',
          icon: Icons.route_outlined,
          accentColor: SaarthiTheme.warningAmber,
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
