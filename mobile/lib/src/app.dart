import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';

/// Defaults to Saarthi's Obsidian Cockpit dark theme; driver can toggle to Sunlit Ivory anytime.
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);

class SaarthiApp extends ConsumerWidget {
  const SaarthiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Saarthi',
      debugShowCheckedModeBanner: false,
      theme: SaarthiTheme.light(),
      darkTheme: SaarthiTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
