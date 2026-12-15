import 'dart:io';

import 'package:ml/src/roadsense_classifier.dart';
import 'package:test/test.dart';

void main() {
  final classifier = RoadSenseClassifier();

  test('detects potholes and speed breaker in demo_bumpy_road.csv', () {
    final csv = File('../../assets/sensors/demo_bumpy_road.csv').readAsStringSync();
    final samples = RoadSenseClassifier.parseCsvTrace(csv);
    expect(samples.length, 1500);

    final events = classifier.detectEvents(samples);
    expect(events, isNotEmpty);
    expect(
      events.any((e) => e.eventType == RoadEventType.pothole),
      isTrue,
    );
    expect(
      events.any((e) => e.eventType == RoadEventType.speedBreaker),
      isTrue,
    );
  });

  test('coarsens coordinates to ~110m grid before storage/sync', () {
    expect(RoadSenseClassifier.coarsenCoord(12.971642), 12.972);
    expect(RoadSenseClassifier.segmentKeyFor(12.971642, 77.594123), '12.972_77.594');
  });
}
