import 'dart:isolate';

import 'package:camera/camera.dart';
import 'package:core_data/core_data.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:ml/ml.dart';

import 'services/camera_pothole_detector.dart';
import 'services/foreground_sensing_service.dart';
import 'services/road_sync_service.dart';

class RoadSenseState {
  const RoadSenseState({
    this.isSensing = false,
    this.isCameraActive = false,
    this.isReplayingDemo = false,
    this.isSyncing = false,
    this.currentSpeedKmh = 0,
    this.statusMessage,
  });

  final bool isSensing;
  final bool isCameraActive;
  final bool isReplayingDemo;
  final bool isSyncing;
  final double currentSpeedKmh;
  final String? statusMessage;

  RoadSenseState copyWith({
    bool? isSensing,
    bool? isCameraActive,
    bool? isReplayingDemo,
    bool? isSyncing,
    double? currentSpeedKmh,
    String? statusMessage,
    bool clearStatus = false,
  }) {
    return RoadSenseState(
      isSensing: isSensing ?? this.isSensing,
      isCameraActive: isCameraActive ?? this.isCameraActive,
      isReplayingDemo: isReplayingDemo ?? this.isReplayingDemo,
      isSyncing: isSyncing ?? this.isSyncing,
      currentSpeedKmh: currentSpeedKmh ?? this.currentSpeedKmh,
      statusMessage: clearStatus ? null : (statusMessage ?? this.statusMessage),
    );
  }
}

final roadSyncServiceProvider = Provider<RoadSyncService>((ref) {
  return RoadSyncService(
    db: ref.watch(databaseProvider),
    dio: ref.watch(dioProvider),
    authRepo: ref.watch(deviceAuthRepositoryProvider),
  );
});

final foregroundSensingServiceProvider =
    Provider<ForegroundSensingService>((ref) {
  final service = ForegroundSensingService();
  ref.onDispose(service.stop);
  return service;
});

final roadSenseControllerProvider =
    StateNotifierProvider<RoadSenseController, RoadSenseState>((ref) {
  return RoadSenseController(
    ref: ref,
    sensing: ref.watch(foregroundSensingServiceProvider),
    syncService: ref.watch(roadSyncServiceProvider),
  );
});

class RoadSenseController extends StateNotifier<RoadSenseState> {
  RoadSenseController({
    required Ref ref,
    required ForegroundSensingService sensing,
    required RoadSyncService syncService,
  })  : _ref = ref,
        _sensing = sensing,
        _syncService = syncService,
        super(const RoadSenseState());

  final Ref _ref;
  final ForegroundSensingService _sensing;
  final RoadSyncService _syncService;
  final CameraPotholeDetector _cameraDetector = CameraPotholeDetector();
  CameraController? cameraController;

  Future<void> toggleSensing() async {
    if (state.isSensing) {
      await _sensing.stop();
      state = state.copyWith(
        isSensing: false,
        currentSpeedKmh: 0,
        statusMessage: 'Background road sensing stopped.',
      );
      return;
    }

    final consent = _ref.read(consentProvider);
    if (consent.demoMode) {
      await replayDemoTrace();
      return;
    }

    if (!consent.locationEnabled) {
      state = state.copyWith(
        statusMessage: 'Enable Location & Motion Sensors in Privacy first.',
      );
      return;
    }

    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      state = state.copyWith(
        statusMessage: 'Location permission denied. Use Demo Mode to test.',
      );
      return;
    }

    await _sensing.start(
      onBumpDetected: _persistBump,
      onSpeedUpdated: (speed) {
        if (mounted) {
          _ref.read(vehicleSpeedKmhProvider.notifier).state = speed;
          state = state.copyWith(currentSpeedKmh: speed);
        }
      },
    );
    if (consent.cloudSyncEnabled) {
      await _syncService.schedulePeriodicSync();
    }
    state = state.copyWith(
      isSensing: true,
      statusMessage: 'Foreground RoadSense active with persistent notification.',
    );
  }

  Future<void> replayDemoTrace() async {
    if (state.isReplayingDemo) return;
    state = state.copyWith(isReplayingDemo: true, clearStatus: true);

    try {
      final csvText =
          await rootBundle.loadString('assets/sensors/demo_bumpy_road.csv');
      final events = await Isolate.run(() {
        final samples = RoadSenseClassifier.parseCsvTrace(csvText);
        return RoadSenseClassifier().detectEvents(samples);
      });

      await _persistBatch(events);
      state = state.copyWith(
        isReplayingDemo: false,
        statusMessage:
            'Replayed 30s sensor trace: logged ${events.length} bump/pothole events.',
      );
    } catch (err) {
      state = state.copyWith(
        isReplayingDemo: false,
        statusMessage: 'Demo trace replay failed: $err',
      );
    }
  }

  Future<void> toggleCameraMode() async {
    if (state.isCameraActive) {
      await cameraController?.stopImageStream().catchError((_) {});
      await cameraController?.dispose();
      cameraController = null;
      state = state.copyWith(
        isCameraActive: false,
        statusMessage: 'Camera pothole mode stopped; zero frames saved.',
      );
      return;
    }

    final consent = _ref.read(consentProvider);
    if (!consent.cameraEnabled) {
      state = state.copyWith(
        statusMessage: 'Enable Dashboard Camera Mode in Privacy first.',
      );
      return;
    }

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        state = state.copyWith(statusMessage: 'No camera available on device.');
        return;
      }
      final ctrl = CameraController(
        cameras.first,
        ResolutionPreset.low,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await ctrl.initialize();
      cameraController = ctrl;
      await ctrl.startImageStream((image) {
        final severity = _cameraDetector.analyzeFrameAndDiscard(image);
        if (severity != null) {
          final bump = DetectedRoadBump(
            id: 'rs_cam_${DateTime.now().microsecondsSinceEpoch}',
            latRounded: 12.972,
            lngRounded: 77.595,
            segmentKey: '12.972_77.595',
            eventType: RoadEventType.pothole,
            severity: double.parse(severity.toStringAsFixed(2)),
            speedKmh: state.currentSpeedKmh,
            source: 'camera',
            recordedAt: DateTime.now(),
          );
          _persistBump(bump);
        }
      });

      state = state.copyWith(
        isCameraActive: true,
        statusMessage:
            'Privacy-safe camera detector active (frames discarded in RAM).',
      );
    } catch (err) {
      state = state.copyWith(
        isCameraActive: false,
        statusMessage: 'Camera init failed: $err',
      );
    }
  }

  Future<void> syncNow() async {
    final consent = _ref.read(consentProvider);
    if (!consent.cloudSyncEnabled) {
      state = state.copyWith(
        statusMessage: 'Enable Opt-in Cloud Sync in Privacy to upload events.',
      );
      return;
    }

    state = state.copyWith(isSyncing: true, clearStatus: true);
    final synced = await _syncService.syncPendingEvents();
    state = state.copyWith(
      isSyncing: false,
      statusMessage: synced > 0
          ? 'Synced $synced anonymised road events to Cloudflare D1.'
          : 'No pending events synced (queue empty or offline).',
    );
  }

  Future<void> _persistBump(DetectedRoadBump bump) => _persistBatch([bump]);

  Future<void> _persistBatch(List<DetectedRoadBump> events) async {
    if (events.isEmpty) return;
    final db = _ref.read(databaseProvider);
    await db.saveRoadEvents(
      events
          .map(
            (e) => RoadEventsCompanion.insert(
              id: e.id,
              latRounded: e.latRounded,
              lngRounded: e.lngRounded,
              segmentKey: e.segmentKey,
              eventType: e.eventType.dbValue,
              severity: e.severity,
              speedKmh: Value(e.speedKmh),
              source: Value(e.source),
              recordedAt: Value(e.recordedAt),
            ),
          )
          .toList(),
    );
  }

  @override
  void dispose() {
    cameraController?.dispose();
    super.dispose();
  }
}
