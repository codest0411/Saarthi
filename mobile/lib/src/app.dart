import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';

class SaarthiApp extends ConsumerWidget {
  const SaarthiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Saarthi',
      debugShowCheckedModeBanner: false,
      theme: SaarthiTheme.light(),
      darkTheme: SaarthiTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
