import 'package:core_data/core_data.dart';
import 'package:feature_echoguard/feature_echoguard.dart';
import 'package:feature_roadsense/feature_roadsense.dart';
import 'package:feature_vaanikhata/feature_vaanikhata.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'screens/consent_screen.dart';
import 'screens/home_screen.dart';
import 'screens/perf_screen.dart';
import 'screens/services_hub_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final consent = ref.watch(consentProvider);

  return GoRouter(
    initialLocation: consent.onboardingCompleted ? '/home' : '/consent',
    routes: [
      GoRoute(
        path: '/consent',
        builder: (context, state) => const ConsentScreen(),
      ),
      GoRoute(
        path: '/perf',
        builder: (context, state) => const PerfScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return _AppShell(location: state.uri.path, child: child);
        },
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/vaanikhata',
            builder: (context, state) => const VaaniKhataScreen(),
          ),
          GoRoute(
            path: '/echoguard',
            builder: (context, state) => const EchoGuardScreen(),
          ),
          GoRoute(
            path: '/roadsense',
            builder: (context, state) => const RoadSenseScreen(),
          ),
          GoRoute(
            path: '/hub',
            builder: (context, state) => const ServicesHubScreen(),
          ),
        ],
      ),
    ],
  );
});

class _AppShell extends ConsumerWidget {
  const _AppShell({
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  static const _routes = [
    '/home',
    '/vaanikhata',
    '/echoguard',
    '/roadsense',
    '/hub',
  ];

  int _indexForLocation() {
    final idx = _routes.indexWhere((r) => location.startsWith(r));
    return idx < 0 ? 0 : idx;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consent = ref.watch(consentProvider);

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onLongPress: () => context.push('/perf'),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Saarthi'),
              if (consent.demoMode) ...[
                const SizedBox(width: 8),
                Chip(
                  label: const Text('DEMO'),
                  visualDensity: VisualDensity.compact,
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                ),
              ],
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Toggle Demo Mode',
            icon: Icon(
              consent.demoMode
                  ? Icons.science_rounded
                  : Icons.science_outlined,
            ),
            onPressed: () =>
                ref.read(consentProvider.notifier).toggleDemoMode(),
          ),
          IconButton(
            tooltip: 'Privacy & Permissions',
            icon: const Icon(Icons.privacy_tip_outlined),
            onPressed: () => context.push('/consent'),
          ),
        ],
      ),
      body: SafeArea(child: child),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indexForLocation(),
        onDestinationSelected: (index) => context.go(_routes[index]),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.mic_none_rounded),
            selectedIcon: Icon(Icons.mic_rounded),
            label: 'Khata',
          ),
          NavigationDestination(
            icon: Icon(Icons.hearing_outlined),
            selectedIcon: Icon(Icons.hearing_rounded),
            label: 'EchoGuard',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_road_outlined),
            selectedIcon: Icon(Icons.add_road_rounded),
            label: 'RoadSense',
          ),
          NavigationDestination(
            icon: Icon(Icons.build_circle_outlined),
            selectedIcon: Icon(Icons.build_circle_rounded),
            label: 'Services',
          ),
        ],
      ),
    );
  }
}
