import 'package:core_data/core_data.dart';
import 'package:core_ui/core_ui.dart';
import 'package:feature_echoguard/feature_echoguard.dart';
import 'package:feature_roadsense/feature_roadsense.dart';
import 'package:feature_vaanikhata/feature_vaanikhata.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app.dart';
import 'screens/consent_screen.dart';
import 'screens/home_screen.dart';
import 'screens/perf_screen.dart';
import 'screens/services_hub_screen.dart';
import 'screens/splash_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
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
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onLongPress: () => context.push('/perf'),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      SaarthiColors.marigold,
                      SaarthiColors.electricTeal,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.explore_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Text('Saarthi'),
              if (consent.demoMode) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: SaarthiColors.marigold.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: SaarthiColors.marigold.withValues(alpha: 0.5),
                    ),
                  ),
                  child: const Text(
                    'DEMO',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: SaarthiColors.marigold,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to Sunlit Theme' : 'Switch to Night Cockpit',
            icon: Icon(isDark ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined),
            onPressed: () {
              ref.read(themeModeProvider.notifier).state =
                  isDark ? ThemeMode.light : ThemeMode.dark;
            },
          ),
          IconButton(
            tooltip: 'Toggle Demo Mode',
            icon: Icon(
              consent.demoMode
                  ? Icons.science_rounded
                  : Icons.science_outlined,
              color: consent.demoMode ? SaarthiColors.marigold : null,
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
