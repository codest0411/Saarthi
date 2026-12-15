import 'dart:math';
import 'dart:typed_data';

import 'package:tflite_flutter/tflite_flutter.dart';

import 'audio_dsp.dart';
import 'echoguard_types.dart';
import 'inference_backend.dart';

/// Runs EchoGuard inference with LiteRT/TFLite (NNAPI -> GPU -> CPU delegate fallback)
/// and falls back cleanly to SpectralEchoGuardClassifier if no .tflite asset is bundled.
class EchoGuardClassifier {
  Interpreter? _interpreter;
  InferenceDelegate _activeDelegate = InferenceDelegate.cpu;
  final SpectralEchoGuardClassifier _spectralFallback =
      SpectralEchoGuardClassifier();

  Future<InferenceDelegate> tryLoadTfliteModel(String assetPath) async {
    final attempts = <(InferenceDelegate, InterpreterOptions Function())>[
      (
        InferenceDelegate.nnapi,
        () => InterpreterOptions()..useNnApiForAndroid = true,
      ),
      (
        InferenceDelegate.gpu,
        () => InterpreterOptions()..addDelegate(GpuDelegateV2()),
      ),
      (
        InferenceDelegate.cpu,
        () => InterpreterOptions()..threads = 2,
      ),
    ];

    for (final attempt in attempts) {
      try {
        _interpreter = await Interpreter.fromAsset(
          assetPath,
          options: attempt.$2(),
        );
        _activeDelegate = attempt.$1;
        return _activeDelegate;
      } catch (_) {
        // Try next delegate or spectral fallback when model asset is absent.
      }
    }
    _activeDelegate = InferenceDelegate.cpu;
    return _activeDelegate;
  }

  EchoGuardPrediction classifyPcm(
    Float32List pcmSamples, {
    Float32List? personalBaseline,
  }) {
    if (_interpreter == null) {
      return _spectralFallback.classifyPcm(
        pcmSamples,
        personalBaseline: personalBaseline,
      );
    }

    final watch = Stopwatch()..start();
    final conditioned = AudioDsp.conditionAndVad(pcmSamples);
    final logMel = AudioDsp.computeLogMel(conditioned.conditionedSamples);

    if (!conditioned.vadActive || logMel.frames.isEmpty) {
      watch.stop();
      return EchoGuardPrediction(
        label: EchoGuardLabel.normal,
        confidence: 0.99,
        probabilities: const {
          EchoGuardLabel.normal: 0.99,
          EchoGuardLabel.beltSqueal: 0.004,
          EchoGuardLabel.brakeGrind: 0.003,
          EchoGuardLabel.engineKnock: 0.003,
        },
        baselineDrift: 0,
        latencyMs: watch.elapsedMicroseconds / 1000.0,
        delegateUsed: _activeDelegate,
        vadActive: false,
        meanProfile: logMel.meanProfile,
      );
    }

    final drift = personalBaseline != null
        ? AudioDsp.cosineDistance(logMel.meanProfile, personalBaseline)
        : 0.0;

    final probs = _runTfliteInference(logMel);
    final best = SpectralEchoGuardClassifier.pickBest(probs);
    watch.stop();

    return EchoGuardPrediction(
      label: best.$1,
      confidence: double.parse(best.$2.toStringAsFixed(3)),
      probabilities: probs,
      baselineDrift: double.parse(drift.toStringAsFixed(4)),
      latencyMs:
          double.parse((watch.elapsedMicroseconds / 1000.0).toStringAsFixed(2)),
      delegateUsed: _activeDelegate,
      vadActive: true,
      meanProfile: logMel.meanProfile,
    );
  }

  Map<EchoGuardLabel, double> _runTfliteInference(LogMelResult logMel) {
    final inputShape = _interpreter!.getInputTensor(0).shape;
    final flatLen = inputShape.last;
    final inputVec = Float32List(flatLen);
    for (var i = 0; i < min(flatLen, logMel.meanProfile.length); i++) {
      inputVec[i] = logMel.meanProfile[i];
    }
    final output = List.generate(1, (_) => List.filled(4, 0.0));
    _interpreter!.run([inputVec], output);

    final raw = output[0];
    return {
      EchoGuardLabel.normal: raw[0].toDouble(),
      EchoGuardLabel.beltSqueal: raw[1].toDouble(),
      EchoGuardLabel.brakeGrind: raw[2].toDouble(),
      EchoGuardLabel.engineKnock: raw[3].toDouble(),
    };
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}
