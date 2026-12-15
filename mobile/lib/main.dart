import 'package:core_data/core_data.dart';
import 'package:feature_roadsense/feature_roadsense.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import 'src/app.dart';

Future<void> main() async {
  final startupWatch = Stopwatch()..start();
  WidgetsFlutterBinding.ensureInitialized();

  await Workmanager().initialize(roadSenseWorkCallback);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
    ],
  );

  // Measure startup latency and initial memory footprint without blocking UI.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    startupWatch.stop();
    final logger = container.read(perfLoggerProvider);
    logger.logMetric(
      category: 'startup',
      name: 'cold_start_ms',
      value: startupWatch.elapsedMilliseconds.toDouble(),
      unit: 'ms',
    );
    logger.logMemorySnapshot('startup_rss');
  });

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const SaarthiApp(),
    ),
  );
}
