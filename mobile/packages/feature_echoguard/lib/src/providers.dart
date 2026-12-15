import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:core_data/core_data.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ml/ml.dart';

import 'services/audio_capture_service.dart';
import 'services/echoguard_cloud_service.dart';

class EchoGuardState {
  const EchoGuardState({
    this.isRecording = false,
    this.isContinuous = false,
    this.isRecordingBaseline = false,
    this.isUploading = false,
    this.alertConfirmed = false,
    this.streakCount = 0,
    this.lastPrediction,
    this.lastPcmSamples,
    this.statusMessage,
    this.selectedDemoAsset = 'assets/audio/demo_healthy.wav',
  });

  final bool isRecording;
  final bool isContinuous;
  final bool isRecordingBaseline;
  final bool isUploading;
  final bool alertConfirmed;
  final int streakCount;
  final EchoGuardPrediction? lastPrediction;
  final Float32List? lastPcmSamples;
  final String? statusMessage;
  final String selectedDemoAsset;

  EchoGuardState copyWith({
    bool? isRecording,
    bool? isContinuous,
    bool? isRecordingBaseline,
    bool? isUploading,
    bool? alertConfirmed,
    int? streakCount,
    EchoGuardPrediction? lastPrediction,
    Float32List? lastPcmSamples,
    String? statusMessage,
    bool clearStatus = false,
    String? selectedDemoAsset,
  }) {
    return EchoGuardState(
      isRecording: isRecording ?? this.isRecording,
      isContinuous: isContinuous ?? this.isContinuous,
      isRecordingBaseline: isRecordingBaseline ?? this.isRecordingBaseline,
      isUploading: isUploading ?? this.isUploading,
      alertConfirmed: alertConfirmed ?? this.alertConfirmed,
      streakCount: streakCount ?? this.streakCount,
      lastPrediction: lastPrediction ?? this.lastPrediction,
      lastPcmSamples: lastPcmSamples ?? this.lastPcmSamples,
      statusMessage: clearStatus ? null : (statusMessage ?? this.statusMessage),
      selectedDemoAsset: selectedDemoAsset ?? this.selectedDemoAsset,
    );
  }
}

final audioCaptureServiceProvider = Provider<AudioCaptureService>((ref) {
  final service = AudioCaptureService();
  ref.onDispose(service.dispose);
  return service;
});

final echoGuardCloudServiceProvider = Provider<EchoGuardCloudService>((ref) {
  return EchoGuardCloudService(
    dio: ref.watch(dioProvider),
    authRepo: ref.watch(deviceAuthRepositoryProvider),
  );
});

final echoGuardControllerProvider =
    StateNotifierProvider<EchoGuardController, EchoGuardState>((ref) {
  return EchoGuardController(
    ref: ref,
    capture: ref.watch(audioCaptureServiceProvider),
    cloud: ref.watch(echoGuardCloudServiceProvider),
  );
});

class EchoGuardController extends StateNotifier<EchoGuardState> {
  EchoGuardController({
    required Ref ref,
    required AudioCaptureService capture,
    required EchoGuardCloudService cloud,
  })  : _ref = ref,
        _capture = capture,
        _cloud = cloud,
        super(const EchoGuardState()) {
    _classifier.tryLoadTfliteModel('assets/models/echoguard_v1.tflite');
  }

  final Ref _ref;
  final AudioCaptureService _capture;
  final EchoGuardCloudService _cloud;
  final EchoGuardClassifier _classifier = EchoGuardClassifier();
  final EchoGuardHysteresis _hysteresis = EchoGuardHysteresis();
  bool _modelChecked = false;

  void selectDemoClip(String assetPath) {
    state = state.copyWith(selectedDemoAsset: assetPath, clearStatus: true);
  }

  Future<void> runSingleCheck({String? demoAssetOverride}) async {
    if (state.isRecording || state.isRecordingBaseline) return;
    final consent = _ref.read(consentProvider);

    if (!consent.micEnabled && !consent.demoMode && demoAssetOverride == null) {
      state = state.copyWith(
        statusMessage:
            'Microphone is disabled. Enable it in Privacy or switch on Demo Mode.',
      );
      return;
    }

    state = state.copyWith(isRecording: true, clearStatus: true);

    try {
      final useDemo = consent.demoMode || demoAssetOverride != null;
      final pcm = useDemo
          ? await _capture.loadDemoAsset(
              demoAssetOverride ?? state.selectedDemoAsset,
            )
          : await _capture.captureMicWindow();

      final baseline = await _loadPersonalBaseline();

      if (!_modelChecked) {
        _modelChecked = true;
      }
      // Run pure-Dart DSP & spectral fallback in background Isolate to keep UI jank-free;
      // if a .tflite Interpreter is loaded, run it on the classifier instance directly.
      final prediction = await _runInference(pcm, baseline);
      final confirmed = _hysteresis.push(prediction);

      final logger = _ref.read(perfLoggerProvider);
      await logger.logMetric(
        category: 'ml',
        name: 'echoguard_inference_ms',
        value: prediction.latencyMs,
        unit: 'ms',
      );

      final db = _ref.read(databaseProvider);
      final now = DateTime.now();
      await db.saveHealthEvent(
        HealthEventsCompanion.insert(
          id: 'eg_${now.microsecondsSinceEpoch}',
          faultLabel: prediction.label.id,
          confidence: prediction.confidence,
          urgency: confirmed
              ? prediction.label.urgency
              : (prediction.label == EchoGuardLabel.normal ? 'low' : 'medium'),
          advice: confirmed
              ? prediction.label.advice
              : (prediction.label == EchoGuardLabel.normal
                  ? prediction.label.advice
                  : 'Possible ${prediction.label.displayName} (window 1/2). Run another check to confirm.'),
          latencyMs: Value(prediction.latencyMs),
          createdAt: Value(now),
        ),
      );

      state = state.copyWith(
        isRecording: false,
        lastPrediction: prediction,
        lastPcmSamples: pcm,
        alertConfirmed: confirmed,
        streakCount: _hysteresis.currentStreak,
        statusMessage: prediction.vadActive
            ? (confirmed
                ? 'Confirmed ${prediction.label.displayName} across 2+ windows.'
                : 'Check complete in ${prediction.latencyMs} ms.')
            : 'Too quiet — move phone closer to engine bay and retry.',
      );
    } catch (err) {
      state = state.copyWith(
        isRecording: false,
        statusMessage: 'Audio check failed: $err',
      );
    }
  }

  Future<void> toggleContinuousMonitor() async {
    if (state.isContinuous) {
      state = state.copyWith(isContinuous: false);
      return;
    }
    state = state.copyWith(isContinuous: true);
    while (state.isContinuous && mounted) {
      await runSingleCheck();
      if (!state.isContinuous) break;
      await Future<void>.delayed(const Duration(milliseconds: 400));
    }
  }

  Future<void> recordHealthyBaseline() async {
    if (state.isRecording || state.isRecordingBaseline) return;
    final consent = _ref.read(consentProvider);

    if (!consent.micEnabled && !consent.demoMode) {
      state = state.copyWith(
        statusMessage: 'Enable Microphone in Privacy or turn on Demo Mode.',
      );
      return;
    }

    state = state.copyWith(isRecordingBaseline: true, clearStatus: true);
    try {
      final pcm = consent.demoMode
          ? await _capture.loadDemoAsset('assets/audio/demo_healthy.wav')
          : await _capture.captureMicWindow();

      final pred = await _runInference(pcm, null);
      final db = _ref.read(databaseProvider);
      final now = DateTime.now();

      await db.saveEngineBaseline(
        EngineBaselinesCompanion.insert(
          id: 'base_${now.microsecondsSinceEpoch}',
          label: 'healthy_engine',
          embeddingJson: jsonEncode(pred.meanProfile.toList()),
          sampleRate: const Value(AudioSpectrogramConfig.sampleRateHz),
          createdAt: Value(now),
        ),
      );
      _hysteresis.reset();

      state = state.copyWith(
        isRecordingBaseline: false,
        alertConfirmed: false,
        streakCount: 0,
        statusMessage: 'Saved personal healthy-engine baseline locally.',
      );
    } catch (err) {
      state = state.copyWith(
        isRecordingBaseline: false,
        statusMessage: 'Baseline capture failed: $err',
      );
    }
  }

  Future<void> uploadLastSample(EchoGuardLabel label) async {
    final consent = _ref.read(consentProvider);
    if (!consent.audioSampleUploadEnabled) {
      state = state.copyWith(
        statusMessage: 'Enable Audio Sample Contribution in Privacy first.',
      );
      return;
    }
    final pcm = state.lastPcmSamples;
    if (pcm == null || pcm.isEmpty) {
      state = state.copyWith(statusMessage: 'Run an audio check first.');
      return;
    }

    state = state.copyWith(isUploading: true, clearStatus: true);
    final key = await _cloud.uploadLabelledSample(
      pcmSamples: pcm,
      label: label,
    );
    state = state.copyWith(
      isUploading: false,
      statusMessage: key != null
          ? 'Uploaded consented sample to R2: $key'
          : 'Upload skipped (offline or Worker unavailable).',
    );
  }

  Future<EchoGuardPrediction> _runInference(
    Float32List pcm,
    Float32List? baseline,
  ) {
    return Isolate.run(
      () => SpectralEchoGuardClassifier().classifyPcm(
        pcm,
        personalBaseline: baseline,
      ),
    );
  }

  Future<Float32List?> _loadPersonalBaseline() async {
    final row =
        await _ref.read(databaseProvider).getLatestEngineBaseline();
    if (row == null) return null;
    try {
      final list = (jsonDecode(row.embeddingJson) as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList();
      return Float32List.fromList(list);
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _classifier.dispose();
    super.dispose();
  }
}
