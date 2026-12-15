import 'dart:math';
import 'dart:typed_data';

import 'audio_dsp.dart';
import 'inference_backend.dart';

enum EchoGuardLabel {
  normal('normal', 'Healthy Engine', 'low'),
  beltSqueal('belt_squeal', 'Belt Squeal', 'medium'),
  brakeGrind('brake_grind', 'Brake Grind', 'high'),
  engineKnock('engine_knock', 'Engine Knock', 'high');

  const EchoGuardLabel(this.id, this.displayName, this.urgency);

  final String id;
  final String displayName;
  final String urgency;

  String get advice {
    switch (this) {
      case EchoGuardLabel.normal:
        return 'Engine and drivetrain sound normal. Safe to continue shift.';
      case EchoGuardLabel.beltSqueal:
        return 'High-pitched belt squeal detected. Inspect fan/alternator belt tension soon.';
      case EchoGuardLabel.brakeGrind:
        return 'Metallic brake grinding heard. Stop safely and inspect brake pads/drums urgently.';
      case EchoGuardLabel.engineKnock:
        return 'Periodic knocking impulse detected. Check engine oil level and spark/injector timing.';
    }
  }
}

class EchoGuardPrediction {
  const EchoGuardPrediction({
    required this.label,
    required this.confidence,
    required this.probabilities,
    required this.baselineDrift,
    required this.latencyMs,
    required this.delegateUsed,
    required this.vadActive,
    required this.meanProfile,
  });

  final EchoGuardLabel label;
  final double confidence;
  final Map<EchoGuardLabel, double> probabilities;
  final double baselineDrift;
  final double latencyMs;
  final InferenceDelegate delegateUsed;
  final bool vadActive;
  final Float32List meanProfile;
}

/// Requires 2+ consecutive anomalous windows before confirming an alert.
class EchoGuardHysteresis {
  EchoGuardHysteresis({this.minConfidence = 0.70, this.requiredStreak = 2});

  final double minConfidence;
  final int requiredStreak;

  EchoGuardLabel? _lastFault;
  int _streak = 0;

  bool push(EchoGuardPrediction prediction) {
    if (prediction.label == EchoGuardLabel.normal ||
        prediction.confidence < minConfidence ||
        !prediction.vadActive) {
      _lastFault = null;
      _streak = 0;
      return false;
    }

    if (_lastFault == prediction.label) {
      _streak += 1;
    } else {
      _lastFault = prediction.label;
      _streak = 1;
    }
    return _streak >= requiredStreak;
  }

  int get currentStreak => _streak;

  void reset() {
    _lastFault = null;
    _streak = 0;
  }
}

/// Pure-Dart spectral EchoGuard classifier (usable standalone or as TFLite fallback).
class SpectralEchoGuardClassifier {
  EchoGuardPrediction classifyPcm(
    Float32List pcmSamples, {
    Float32List? personalBaseline,
  }) {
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
        delegateUsed: InferenceDelegate.cpu,
        vadActive: false,
        meanProfile: logMel.meanProfile,
      );
    }

    final drift = personalBaseline != null
        ? AudioDsp.cosineDistance(logMel.meanProfile, personalBaseline)
        : 0.0;

    final probs = scoreLogMel(logMel, drift);
    final best = pickBest(probs);
    watch.stop();

    return EchoGuardPrediction(
      label: best.$1,
      confidence: double.parse(best.$2.toStringAsFixed(3)),
      probabilities: probs,
      baselineDrift: double.parse(drift.toStringAsFixed(4)),
      latencyMs:
          double.parse((watch.elapsedMicroseconds / 1000.0).toStringAsFixed(2)),
      delegateUsed: InferenceDelegate.cpu,
      vadActive: true,
      meanProfile: logMel.meanProfile,
    );
  }

  static Map<EchoGuardLabel, double> scoreLogMel(
    LogMelResult logMel,
    double baselineDrift,
  ) {
    final high = logMel.highFreqRatio;
    final mid = logMel.midFreqRatio;
    final low = logMel.lowRpmRatio;
    final imp = logMel.impulsiveness;

    final squealLogit = (high * 9.5) - (mid * 1.5) - 1.2 + baselineDrift * 1.5;
    final grindLogit = (mid * 6.5) + (high * 2.5) - (imp > 5 ? 1.0 : 0.0) - 1.4;
    final knockLogit = ((imp - 2.2) * 1.15) + (mid * 2.0) - 1.1 + baselineDrift;
    final normalLogit = (low * 4.2) - (high * 4.0) - max(0.0, imp - 2.5) * 0.6;

    final logits = [normalLogit, squealLogit, grindLogit, knockLogit];
    final maxLogit = logits.reduce(max);
    final exps = logits.map((l) => exp(l - maxLogit)).toList();
    final sumExp = exps.reduce((a, b) => a + b);

    return {
      EchoGuardLabel.normal: exps[0] / sumExp,
      EchoGuardLabel.beltSqueal: exps[1] / sumExp,
      EchoGuardLabel.brakeGrind: exps[2] / sumExp,
      EchoGuardLabel.engineKnock: exps[3] / sumExp,
    };
  }

  static (EchoGuardLabel, double) pickBest(Map<EchoGuardLabel, double> probs) {
    var bestLabel = EchoGuardLabel.normal;
    var bestProb = -1.0;
    for (final entry in probs.entries) {
      if (entry.value > bestProb) {
        bestProb = entry.value;
        bestLabel = entry.key;
      }
    }
    return (bestLabel, bestProb);
  }
}
