import 'package:core_data/core_data.dart';
import 'package:feature_echoguard/feature_echoguard.dart';
import 'package:feature_roadsense/feature_roadsense.dart';
import 'package:feature_vaanikhata/feature_vaanikhata.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Runs an end-to-end stage demo using the exact real RoadSense, VaaniKhata,
/// and EchoGuard pipelines over bundled assets.
class DemoRunner {
  static Future<void> runFullDemoFlow(WidgetRef ref) async {
    final consentCtrl = ref.read(consentProvider.notifier);
    final currentConsent = ref.read(consentProvider);
    if (!currentConsent.demoMode) {
      await consentCtrl.update(currentConsent.copyWith(demoMode: true));
    }

    // 1) Replay 30s RoadSense IMU+GPS trace into Drift RoadEvents
    await ref.read(roadSenseControllerProvider.notifier).replayDemoTrace();

    // 2) Parse & save Hindi + English VaaniKhata sample entries into Drift
    final vaani = ref.read(vaaniControllerProvider.notifier);
    vaani.setLanguage('hi');
    await vaani.parseTranscript('Aaj 450 ka fuel, Ramesh ne 200 udhaar liya');
    await vaani.confirmAndSaveDrafts();
    await vaani.parseTranscript('2200 trip kamai, 150 puncture repair');
    await vaani.confirmAndSaveDrafts();

    // 3) Run EchoGuard over bundled brake grind clip (2 windows for hysteresis)
    final echo = ref.read(echoGuardControllerProvider.notifier);
    await echo.recordHealthyBaseline();
    await echo.runSingleCheck(
      demoAssetOverride: 'assets/audio/demo_brake_grind.wav',
    );
    await echo.runSingleCheck(
      demoAssetOverride: 'assets/audio/demo_brake_grind.wav',
    );
  }
}
