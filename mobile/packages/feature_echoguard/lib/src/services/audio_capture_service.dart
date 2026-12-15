import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:ml/ml.dart';
import 'package:record/record.dart';

class DemoAudioClip {
  const DemoAudioClip({
    required this.assetPath,
    required this.label,
    required this.title,
  });

  final String assetPath;
  final EchoGuardLabel label;
  final String title;

  static const clips = <DemoAudioClip>[
    DemoAudioClip(
      assetPath: 'assets/audio/demo_healthy.wav',
      label: EchoGuardLabel.normal,
      title: 'Healthy Engine',
    ),
    DemoAudioClip(
      assetPath: 'assets/audio/demo_belt_squeal.wav',
      label: EchoGuardLabel.beltSqueal,
      title: 'Belt Squeal',
    ),
    DemoAudioClip(
      assetPath: 'assets/audio/demo_brake_grind.wav',
      label: EchoGuardLabel.brakeGrind,
      title: 'Brake Grind',
    ),
    DemoAudioClip(
      assetPath: 'assets/audio/demo_engine_knock.wav',
      label: EchoGuardLabel.engineKnock,
      title: 'Engine Knock',
    ),
  ];
}

/// Captures a fixed 16 kHz mono PCM window from the Android microphone or Demo WAV assets.
class AudioCaptureService {
  final AudioRecorder _recorder = AudioRecorder();

  Future<Float32List> captureMicWindow({
    int seconds = AudioSpectrogramConfig.windowSeconds,
  }) async {
    final hasPerm = await _recorder.hasPermission();
    if (!hasPerm) {
      throw StateError('Microphone permission not granted.');
    }

    final targetSamples = AudioSpectrogramConfig.sampleRateHz * seconds;
    final buffer = BytesBuilder(copy: false);
    final completer = Completer<Float32List>();

    final stream = await _recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: AudioSpectrogramConfig.sampleRateHz,
        numChannels: 1,
      ),
    );

    late StreamSubscription<Uint8List> sub;
    Timer? timeout;

    Future<void> finish() async {
      timeout?.cancel();
      await sub.cancel();
      await _recorder.stop();
      if (!completer.isCompleted) {
        final raw = buffer.takeBytes();
        final pcm = AudioDsp.decodeRawPcm16(raw);
        if (pcm.length >= targetSamples) {
          completer.complete(Float32List.sublistView(pcm, 0, targetSamples));
        } else {
          completer.complete(pcm);
        }
      }
    }

    sub = stream.listen(
      (chunk) {
        buffer.add(chunk);
        if (buffer.length >= targetSamples * 2) {
          finish();
        }
      },
      onError: (Object err) async {
        timeout?.cancel();
        await _recorder.stop();
        if (!completer.isCompleted) {
          completer.completeError(err);
        }
      },
    );

    timeout = Timer(Duration(seconds: seconds + 1), finish);
    return completer.future;
  }

  Future<Float32List> loadDemoAsset(String assetPath) async {
    final byteData = await rootBundle.load(assetPath);
    return AudioDsp.decodeWavPcm16(byteData.buffer.asUint8List());
  }

  static Uint8List encodePcm16Wav(
    Float32List samples, {
    int sampleRate = AudioSpectrogramConfig.sampleRateHz,
  }) {
    final dataBytes = samples.length * 2;
    final totalSize = 44 + dataBytes;
    final bd = ByteData(totalSize);

    void writeAscii(int offset, String text) {
      for (var i = 0; i < text.length; i++) {
        bd.setUint8(offset + i, text.codeUnitAt(i));
      }
    }

    writeAscii(0, 'RIFF');
    bd.setUint32(4, totalSize - 8, Endian.little);
    writeAscii(8, 'WAVE');
    writeAscii(12, 'fmt ');
    bd.setUint32(16, 16, Endian.little);
    bd.setUint16(20, 1, Endian.little);
    bd.setUint16(22, 1, Endian.little);
    bd.setUint32(24, sampleRate, Endian.little);
    bd.setUint32(28, sampleRate * 2, Endian.little);
    bd.setUint16(32, 2, Endian.little);
    bd.setUint16(34, 16, Endian.little);
    writeAscii(36, 'data');
    bd.setUint32(40, dataBytes, Endian.little);

    for (var i = 0; i < samples.length; i++) {
      final pcm = (samples[i] * 32767.0).round().clamp(-32768, 32767);
      bd.setInt16(44 + i * 2, pcm, Endian.little);
    }
    return bd.buffer.asUint8List();
  }

  Future<void> dispose() async {
    await _recorder.dispose();
  }
}
