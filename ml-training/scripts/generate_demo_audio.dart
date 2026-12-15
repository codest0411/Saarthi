import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

/// Generates realistic 16 kHz mono 16-bit PCM demo WAV clips for EchoGuard Demo Mode.
void main() {
  const sampleRate = 16000;
  const seconds = 4;
  const numSamples = sampleRate * seconds;

  final outDir = Directory('mobile/assets/audio');
  outDir.createSync(recursive: true);

  final rng = Random(42);

  _writeWav(
    File('${outDir.path}/demo_healthy.wav'),
    sampleRate,
    _generateHealthy(numSamples, sampleRate, rng),
  );
  _writeWav(
    File('${outDir.path}/demo_belt_squeal.wav'),
    sampleRate,
    _generateBeltSqueal(numSamples, sampleRate, rng),
  );
  _writeWav(
    File('${outDir.path}/demo_brake_grind.wav'),
    sampleRate,
    _generateBrakeGrind(numSamples, sampleRate, rng),
  );
  _writeWav(
    File('${outDir.path}/demo_engine_knock.wav'),
    sampleRate,
    _generateEngineKnock(numSamples, sampleRate, rng),
  );

  final labelsFile = File('mobile/assets/models/echoguard_labels.txt');
  labelsFile.parent.createSync(recursive: true);
  labelsFile.writeAsStringSync('normal\nbelt_squeal\nbrake_grind\nengine_knock\n');

  stdout.writeln('Generated 4 EchoGuard 16 kHz WAV assets in ${outDir.path}');
}

Float32List _generateHealthy(int n, int sr, Random rng) {
  final out = Float32List(n);
  for (var i = 0; i < n; i++) {
    final t = i / sr;
    final fundamental = 0.28 * sin(2 * pi * 115 * t) +
        0.16 * sin(2 * pi * 230 * t) +
        0.09 * sin(2 * pi * 345 * t);
    final rumble = (rng.nextDouble() * 2 - 1) * 0.03;
    out[i] = (fundamental + rumble).clamp(-0.95, 0.95);
  }
  return out;
}

Float32List _generateBeltSqueal(int n, int sr, Random rng) {
  final out = _generateHealthy(n, sr, rng);
  for (var i = 0; i < n; i++) {
    final t = i / sr;
    final mod = 0.55 + 0.45 * sin(2 * pi * 5.5 * t);
    final squeal = mod *
        (0.38 * sin(2 * pi * 3200 * t) + 0.16 * sin(2 * pi * 6400 * t));
    out[i] = (out[i] * 0.65 + squeal).clamp(-0.95, 0.95);
  }
  return out;
}

Float32List _generateBrakeGrind(int n, int sr, Random rng) {
  final out = _generateHealthy(n, sr, rng);
  for (var i = 0; i < n; i++) {
    final t = i / sr;
    final brakeGate = (t % 1.2) < 0.85 ? 1.0 : 0.15;
    final harsh = (rng.nextDouble() * 2 - 1) * 0.30 +
        0.22 * sin(2 * pi * 1650 * t + 1.8 * sin(2 * pi * 75 * t)) +
        0.18 * sin(2 * pi * 2450 * t);
    out[i] = (out[i] * 0.6 + brakeGate * harsh).clamp(-0.95, 0.95);
  }
  return out;
}

Float32List _generateEngineKnock(int n, int sr, Random rng) {
  final out = _generateHealthy(n, sr, rng);
  const knockPeriod = 3555; // ~4.5 Hz cyclic knock
  for (var i = 0; i < n; i++) {
    final phase = i % knockPeriod;
    final dt = phase / sr;
    final env = exp(-dt * 45.0);
    final impulse =
        env * (0.58 * sin(2 * pi * 760 * dt) + 0.34 * sin(2 * pi * 1520 * dt));
    out[i] = (out[i] * 0.65 + impulse).clamp(-0.95, 0.95);
  }
  return out;
}

void _writeWav(File file, int sampleRate, Float32List samples) {
  final dataBytes = samples.length * 2;
  final totalSize = 44 + dataBytes;
  final bytes = ByteData(totalSize);

  void writeAscii(int offset, String text) {
    for (var i = 0; i < text.length; i++) {
      bytes.setUint8(offset + i, text.codeUnitAt(i));
    }
  }

  writeAscii(0, 'RIFF');
  bytes.setUint32(4, totalSize - 8, Endian.little);
  writeAscii(8, 'WAVE');
  writeAscii(12, 'fmt ');
  bytes.setUint32(16, 16, Endian.little); // PCM header size
  bytes.setUint16(20, 1, Endian.little); // PCM format
  bytes.setUint16(22, 1, Endian.little); // Mono
  bytes.setUint32(24, sampleRate, Endian.little);
  bytes.setUint32(28, sampleRate * 2, Endian.little);
  bytes.setUint16(32, 2, Endian.little);
  bytes.setUint16(34, 16, Endian.little);
  writeAscii(36, 'data');
  bytes.setUint32(40, dataBytes, Endian.little);

  for (var i = 0; i < samples.length; i++) {
    final pcm = (samples[i] * 32767.0).round().clamp(-32768, 32767);
    bytes.setInt16(44 + i * 2, pcm, Endian.little);
  }

  file.writeAsBytesSync(bytes.buffer.asUint8List());
}
