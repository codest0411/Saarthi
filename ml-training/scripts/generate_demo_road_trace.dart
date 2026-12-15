import 'dart:io';
import 'dart:math';

/// Generates a 30-second 50 Hz IMU + GPS CSV trace for RoadSense Demo Mode.
void main() {
  const hz = 50;
  const totalSeconds = 30;
  const totalSamples = hz * totalSeconds;
  final rng = Random(7);

  final out = StringBuffer()
    ..writeln('timestampMs,ax,ay,az,gx,gy,gz,lat,lng,speedKmh');

  for (var i = 0; i < totalSamples; i++) {
    final t = i / hz;
    final ts = i * 20;
    var az = 9.81 + (rng.nextDouble() * 2 - 1) * 0.25;
    var gx = (rng.nextDouble() * 2 - 1) * 0.05;
    var gy = (rng.nextDouble() * 2 - 1) * 0.05;
    final speed = 28.0 + 4.0 * sin(t * 0.3);

    // 1) Speed breaker around t = 6.0s - 6.6s (broad smooth hump)
    if (t >= 6.0 && t <= 6.55) {
      final phase = (t - 6.0) / 0.55;
      az += 4.2 * sin(pi * phase);
      gx += 0.35 * cos(pi * phase);
    }

    // 2) Sharp pothole around t = 12.2s (sharp negative drop + rebound + gyro jolt)
    if (t >= 12.16 && t <= 12.34) {
      final phase = (t - 12.16) / 0.18;
      az += phase < 0.5 ? -7.2 : 6.4;
      gx += 1.6;
      gy += 1.1;
    }

    // 3) Rough patch around t = 18.0s - 20.5s
    if (t >= 18.0 && t <= 20.5) {
      az += (rng.nextDouble() * 2 - 1) * 3.1;
      gx += (rng.nextDouble() * 2 - 1) * 0.6;
    }

    // 4) Second deep pothole around t = 25.0s
    if (t >= 24.95 && t <= 25.12) {
      final phase = (t - 24.95) / 0.17;
      az += phase < 0.5 ? -8.4 : 7.0;
      gx -= 1.8;
      gy += 1.2;
    }

    final lat = 12.9352 + (i * 0.000004);
    final lng = 77.6245 + (i * 0.000003);

    out.writeln(
      '$ts,0.12,-0.08,${az.toStringAsFixed(3)},${gx.toStringAsFixed(3)},${gy.toStringAsFixed(3)},0.02,${lat.toStringAsFixed(6)},${lng.toStringAsFixed(6)},${speed.toStringAsFixed(1)}',
    );
  }

  final file = File('mobile/assets/sensors/demo_bumpy_road.csv');
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(out.toString());
  stdout.writeln('Generated ${file.path} ($totalSamples samples)');
}
