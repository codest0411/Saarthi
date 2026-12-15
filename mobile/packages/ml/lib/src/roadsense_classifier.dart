import 'dart:math';

enum RoadEventType {
  pothole('pothole', 'Pothole'),
  speedBreaker('speed_breaker', 'Speed Breaker'),
  roughPatch('rough_patch', 'Rough Patch');

  const RoadEventType(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static RoadEventType fromDb(String value) {
    return RoadEventType.values.firstWhere(
      (e) => e.dbValue == value,
      orElse: () => RoadEventType.roughPatch,
    );
  }
}

class ImuSample {
  const ImuSample({
    required this.timestampMs,
    required this.ax,
    required this.ay,
    required this.az,
    required this.gx,
    required this.gy,
    required this.gz,
    required this.lat,
    required this.lng,
    required this.speedKmh,
  });

  final int timestampMs;
  final double ax;
  final double ay;
  final double az;
  final double gx;
  final double gy;
  final double gz;
  final double lat;
  final double lng;
  final double speedKmh;
}

class DetectedRoadBump {
  const DetectedRoadBump({
    required this.id,
    required this.latRounded,
    required this.lngRounded,
    required this.segmentKey,
    required this.eventType,
    required this.severity,
    required this.speedKmh,
    required this.source,
    required this.recordedAt,
  });

  final String id;
  final double latRounded;
  final double lngRounded;
  final String segmentKey;
  final RoadEventType eventType;
  final double severity;
  final double speedKmh;
  final String source;
  final DateTime recordedAt;
}

/// Windowed IMU + GPS bump detector separating potholes, speed breakers, and rough patches.
class RoadSenseClassifier {
  static const double gravity = 9.81;
  static const double triggerDeltaMs2 = 3.2;

  static double coarsenCoord(double value) => (value * 1000).round() / 1000.0;

  static String segmentKeyFor(double lat, double lng) {
    final cLat = coarsenCoord(lat);
    final cLng = coarsenCoord(lng);
    return '${cLat.toStringAsFixed(3)}_${cLng.toStringAsFixed(3)}';
  }

  /// Parses CSV lines: timestampMs,ax,ay,az,gx,gy,gz,lat,lng,speedKmh
  static List<ImuSample> parseCsvTrace(String csvText) {
    final lines = csvText
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty && !l.startsWith('timestamp'))
        .toList();

    final samples = <ImuSample>[];
    for (final line in lines) {
      final cols = line.split(',');
      if (cols.length < 10) continue;
      final ts = int.tryParse(cols[0]);
      final vals = cols.sublist(1, 10).map(double.tryParse).toList();
      if (ts == null || vals.any((v) => v == null)) continue;
      samples.add(
        ImuSample(
          timestampMs: ts,
          ax: vals[0]!,
          ay: vals[1]!,
          az: vals[2]!,
          gx: vals[3]!,
          gy: vals[4]!,
          gz: vals[5]!,
          lat: vals[6]!,
          lng: vals[7]!,
          speedKmh: vals[8]!,
        ),
      );
    }
    return samples;
  }

  /// Scans a 50 Hz IMU sequence in 1.0s windows (50 samples) with 50% overlap.
  List<DetectedRoadBump> detectEvents(
    List<ImuSample> samples, {
    DateTime? baseTime,
  }) {
    if (samples.length < 25) return const [];
    final origin = baseTime ?? DateTime.now();
    const windowSize = 40;
    const step = 30;
    final detected = <DetectedRoadBump>[];
    var lastEventTs = -10000;

    for (var start = 0; start + windowSize <= samples.length; start += step) {
      final window = samples.sublist(start, start + windowSize);
      final center = window[windowSize ~/ 2];
      if (center.timestampMs - lastEventTs < 900) continue;

      final event = classifyWindow(window, timestamp: origin.add(Duration(milliseconds: center.timestampMs)));
      if (event != null) {
        detected.add(event);
        lastEventTs = center.timestampMs;
      }
    }
    return detected;
  }

  DetectedRoadBump? classifyWindow(
    List<ImuSample> window, {
    DateTime? timestamp,
  }) {
    if (window.isEmpty) return null;
    final mid = window[window.length ~/ 2];

    var maxAbsAzDelta = 0.0;
    var minAzDelta = 0.0;
    var maxAzDelta = 0.0;
    var activeCount = 0;
    var sumSqDelta = 0.0;
    var maxGyro = 0.0;

    for (final s in window) {
      final dz = s.az - gravity;
      final absDz = dz.abs();
      if (absDz > maxAbsAzDelta) maxAbsAzDelta = absDz;
      if (dz < minAzDelta) minAzDelta = dz;
      if (dz > maxAzDelta) maxAzDelta = dz;
      if (absDz >= 2.1) activeCount++;
      sumSqDelta += dz * dz;

      final gyroMag = sqrt(s.gx * s.gx + s.gy * s.gy + s.gz * s.gz);
      if (gyroMag > maxGyro) maxGyro = gyroMag;
    }

    if (maxAbsAzDelta < triggerDeltaMs2 && sqrt(sumSqDelta / window.length) < 1.8) {
      return null;
    }

    final rmsDelta = sqrt(sumSqDelta / window.length);
    final crestFactor = maxAbsAzDelta / (rmsDelta + 1e-6);

    // Potholes create sharp negative drop + rebound spikes with high crest factor and gyro jolt.
    // Speed breakers create broader, more symmetric humps across >10 samples (~200+ ms).
    RoadEventType type;
    if (crestFactor >= 2.25 && (minAzDelta < -3.0 || maxGyro >= 1.1) && mid.speedKmh >= 15) {
      type = RoadEventType.pothole;
    } else if (activeCount >= 11 && maxAzDelta > 2.8 && crestFactor < 2.35) {
      type = RoadEventType.speedBreaker;
    } else {
      type = RoadEventType.roughPatch;
    }

    final severity = ((maxAbsAzDelta / 10.5) + (maxGyro / 4.0) * 0.25)
        .clamp(0.15, 1.0);
    final ts = timestamp ?? DateTime.now();
    final cLat = coarsenCoord(mid.lat);
    final cLng = coarsenCoord(mid.lng);

    return DetectedRoadBump(
      id: 'rs_${ts.microsecondsSinceEpoch}_${mid.timestampMs}',
      latRounded: cLat,
      lngRounded: cLng,
      segmentKey: '${cLat.toStringAsFixed(3)}_${cLng.toStringAsFixed(3)}',
      eventType: type,
      severity: double.parse(severity.toStringAsFixed(2)),
      speedKmh: double.parse(mid.speedKmh.toStringAsFixed(1)),
      source: 'imu',
      recordedAt: ts,
    );
  }

  /// Computes a 0-100 road quality score (100 = smooth).
  static double computeQualityScore(List<DetectedRoadBump> events) {
    if (events.isEmpty) return 96.0;
    var penalty = 0.0;
    for (final e in events) {
      final weight = e.eventType == RoadEventType.pothole ? 14.0 : 6.0;
      penalty += e.severity * weight;
    }
    return (100.0 - penalty).clamp(10.0, 100.0);
  }
}
