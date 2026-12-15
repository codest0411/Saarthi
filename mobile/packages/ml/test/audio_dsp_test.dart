import 'dart:io';

import 'package:ml/src/audio_dsp.dart';
import 'package:ml/src/echoguard_types.dart';
import 'package:test/test.dart';

void main() {
  final classifier = SpectralEchoGuardClassifier();

  test('classifies bundled 16 kHz demo WAV clips accurately and under 100 ms', () {
    final samples = <String, EchoGuardLabel>{
      '../../assets/audio/demo_healthy.wav': EchoGuardLabel.normal,
      '../../assets/audio/demo_belt_squeal.wav': EchoGuardLabel.beltSqueal,
      '../../assets/audio/demo_brake_grind.wav': EchoGuardLabel.brakeGrind,
      '../../assets/audio/demo_engine_knock.wav': EchoGuardLabel.engineKnock,
    };

    for (final entry in samples.entries) {
      final bytes = File(entry.key).readAsBytesSync();
      final pcm = AudioDsp.decodeWavPcm16(bytes);
      final pred = classifier.classifyPcm(pcm);

      expect(pred.vadActive, isTrue);
      expect(pred.label, entry.value, reason: 'Mismatch on ${entry.key}');
      expect(pred.latencyMs, lessThan(100.0));
    }
  });

  test('hysteresis requires 2 consecutive anomalous windows before alerting', () {
    final hysteresis = EchoGuardHysteresis(minConfidence: 0.70, requiredStreak: 2);
    final squealBytes =
        File('../../assets/audio/demo_belt_squeal.wav').readAsBytesSync();
    final squealPcm = AudioDsp.decodeWavPcm16(squealBytes);

    final first = classifier.classifyPcm(squealPcm);
    expect(hysteresis.push(first), isFalse);

    final second = classifier.classifyPcm(squealPcm);
    expect(hysteresis.push(second), isTrue);
  });
}
