import 'dart:async';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:geolocator/geolocator.dart';
import 'package:ml/ml.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Manages persistent foreground notification + throttled IMU/GPS bump detection.
class ForegroundSensingService {
  final RoadSenseClassifier _classifier = RoadSenseClassifier();
  final List<ImuSample> _window = [];

  StreamSubscription<AccelerometerEvent>? _accelSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;
  StreamSubscription<Position>? _gpsSub;

  double _gx = 0;
  double _gy = 0;
  double _gz = 0;
  double _lat = 12.9716;
  double _lng = 77.5946;
  double _speedKmh = 0;
  bool _running = false;
  DateTime _lastEmit = DateTime.fromMillisecondsSinceEpoch(0);

  bool get isRunning => _running;
  double get currentSpeedKmh => _speedKmh;

  static void initForegroundOptions() {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'saarthi_roadsense',
        channelName: 'Saarthi RoadSense',
        channelDescription:
            'Detects potholes and rough roads locally in the background.',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(10000),
        allowWakeLock: false,
      ),
    );
  }

  Future<void> start({
    required void Function(DetectedRoadBump event) onBumpDetected,
    required void Function(double speedKmh) onSpeedUpdated,
  }) async {
    if (_running) return;
    _running = true;

    initForegroundOptions();
    await FlutterForegroundTask.startService(
      serviceId: 401,
      notificationTitle: 'Saarthi RoadSense Active',
      notificationText: 'Monitoring road bumps locally (<3%/hr budget)',
    );

    _gyroSub = gyroscopeEventStream(
      samplingPeriod: const Duration(milliseconds: 20),
    ).listen((g) {
      _gx = g.x;
      _gy = g.y;
      _gz = g.z;
    });

    _gpsSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        distanceFilter: 15,
      ),
    ).listen((pos) {
      _lat = pos.latitude;
      _lng = pos.longitude;
      _speedKmh = (pos.speed * 3.6).clamp(0.0, 160.0);
      onSpeedUpdated(_speedKmh);
    });

    _accelSub = accelerometerEventStream(
      samplingPeriod: const Duration(milliseconds: 20),
    ).listen((a) {
      // Save battery when vehicle is stationary (allows initial calibration if GPS has no fix yet).
      if (_speedKmh > 0 && _speedKmh < 2.0) {
        return;
      }
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      _window.add(
        ImuSample(
          timestampMs: nowMs,
          ax: a.x,
          ay: a.y,
          az: a.z,
          gx: _gx,
          gy: _gy,
          gz: _gz,
          lat: _lat,
          lng: _lng,
          speedKmh: _speedKmh,
        ),
      );
      if (_window.length > 50) {
        _window.removeAt(0);
      }
      if (_window.length >= 40 &&
          DateTime.now().difference(_lastEmit).inMilliseconds >= 950) {
        final detected = _classifier.classifyWindow(_window);
        if (detected != null) {
          _lastEmit = DateTime.now();
          onBumpDetected(detected);
        }
      }
    });
  }

  Future<void> stop() async {
    if (!_running) return;
    _running = false;
    await _accelSub?.cancel();
    await _gyroSub?.cancel();
    await _gpsSub?.cancel();
    _accelSub = null;
    _gyroSub = null;
    _gpsSub = null;
    _window.clear();
    await FlutterForegroundTask.stopService();
  }
}
