import 'dart:math';
import 'dart:typed_data';

import 'inference_backend.dart';

class AudioConditioningResult {
  const AudioConditioningResult({
    required this.conditionedSamples,
    required this.rms,
    required this.vadActive,
    required this.rpmBandRatio,
  });

  final Float32List conditionedSamples;
  final double rms;
  final bool vadActive;
  final double rpmBandRatio;
}

class LogMelResult {
  const LogMelResult({
    required this.frames,
    required this.meanProfile,
    required this.impulsiveness,
    required this.highFreqRatio,
    required this.midFreqRatio,
    required this.lowRpmRatio,
  });

  final List<Float32List> frames;
  final Float32List meanProfile;
  final double impulsiveness;
  final double highFreqRatio;
  final double midFreqRatio;
  final double lowRpmRatio;
}

/// Pure-Dart audio DSP pipeline: WAV decoding, VAD, RPM-band conditioning, and 64-bin log-mel.
class AudioDsp {
  static Float32List decodeWavPcm16(Uint8List wavBytes) {
    if (wavBytes.length < 44) return Float32List(0);
    final data = ByteData.sublistView(wavBytes);
    // Find 'data' chunk in case extra metadata chunks exist.
    var offset = 12;
    var dataOffset = 44;
    var dataSize = wavBytes.length - 44;
    while (offset + 8 <= wavBytes.length) {
      final chunkId = String.fromCharCodes(wavBytes.sublist(offset, offset + 4));
      final chunkSize = data.getUint32(offset + 4, Endian.little);
      if (chunkId == 'data') {
        dataOffset = offset + 8;
        dataSize = min(chunkSize, wavBytes.length - dataOffset);
        break;
      }
      offset += 8 + chunkSize;
    }

    final sampleCount = dataSize ~/ 2;
    final samples = Float32List(sampleCount);
    for (var i = 0; i < sampleCount; i++) {
      final s = data.getInt16(dataOffset + i * 2, Endian.little);
      samples[i] = s / 32768.0;
    }
    return samples;
  }

  static Float32List decodeRawPcm16(Uint8List pcmBytes) {
    final sampleCount = pcmBytes.length ~/ 2;
    final data = ByteData.sublistView(pcmBytes);
    final out = Float32List(sampleCount);
    for (var i = 0; i < sampleCount; i++) {
      out[i] = data.getInt16(i * 2, Endian.little) / 32768.0;
    }
    return out;
  }

  /// Applies simple VAD + 1st-order 75 Hz high-pass filter to attenuate wind/road rumble.
  static AudioConditioningResult conditionAndVad(
    Float32List input, {
    int sampleRate = AudioSpectrogramConfig.sampleRateHz,
  }) {
    if (input.isEmpty) {
      return AudioConditioningResult(
        conditionedSamples: Float32List(0),
        rms: 0,
        vadActive: false,
        rpmBandRatio: 0,
      );
    }

    final out = Float32List(input.length);
    // RC high-pass alpha for ~75 Hz cutoff at 16 kHz.
    final dt = 1.0 / sampleRate;
    final rc = 1.0 / (2 * pi * 75.0);
    final alpha = rc / (rc + dt);

    var prevX = 0.0;
    var prevY = 0.0;
    var sumSq = 0.0;

    for (var i = 0; i < input.length; i++) {
      final x = input[i];
      final y = alpha * (prevY + x - prevX);
      prevX = x;
      prevY = y;
      out[i] = y;
      sumSq += y * y;
    }

    final rms = sqrt(sumSq / out.length);
    final vadActive = rms >= 0.012;
    return AudioConditioningResult(
      conditionedSamples: out,
      rms: rms,
      vadActive: vadActive,
      rpmBandRatio: vadActive ? 1.0 : 0.0,
    );
  }

  /// Computes 64-bin log-mel spectrogram frames and summary band metrics.
  static LogMelResult computeLogMel(
    Float32List samples, {
    int sampleRate = AudioSpectrogramConfig.sampleRateHz,
    int fftSize = AudioSpectrogramConfig.fftSize,
    int hopLength = AudioSpectrogramConfig.hopLength,
    int numMelBins = AudioSpectrogramConfig.numMelBins,
  }) {
    final targetLength = min(samples.length, AudioSpectrogramConfig.numSamples);
    if (targetLength < fftSize) {
      return LogMelResult(
        frames: const [],
        meanProfile: Float32List(numMelBins),
        impulsiveness: 0,
        highFreqRatio: 0,
        midFreqRatio: 0,
        lowRpmRatio: 0,
      );
    }

    final hann = _buildHannWindow(fftSize);
    final filterbank = _buildMelFilterbank(
      sampleRate: sampleRate,
      fftSize: fftSize,
      numMelBins: numMelBins,
      fMin: 60,
      fMax: 7600,
    );

    final frames = <Float32List>[];
    final meanProfile = Float32List(numMelBins);
    final frameEnergies = <double>[];

    final real = Float64List(fftSize);
    final imag = Float64List(fftSize);
    final specBins = fftSize ~/ 2 + 1;
    final powerSpec = Float64List(specBins);

    var lowBandEnergy = 0.0; // ~80 - 650 Hz (engine RPM harmonics)
    var midBandEnergy = 0.0; // ~650 - 2600 Hz (knocking & brake resonance)
    var highBandEnergy = 0.0; // ~2600 - 6800 Hz (belt squeal & abrasive grind)

    for (var start = 0; start + fftSize <= targetLength; start += hopLength) {
      var frameEnergy = 0.0;
      for (var i = 0; i < fftSize; i++) {
        final windowed = samples[start + i] * hann[i];
        real[i] = windowed;
        imag[i] = 0.0;
        frameEnergy += windowed * windowed;
      }
      frameEnergies.add(frameEnergy);

      _fftInPlace(real, imag);

      for (var k = 0; k < specBins; k++) {
        final magSq = real[k] * real[k] + imag[k] * imag[k];
        powerSpec[k] = magSq / fftSize;
        final freq = k * sampleRate / fftSize;
        if (freq >= 80 && freq < 650) {
          lowBandEnergy += powerSpec[k];
        } else if (freq >= 650 && freq < 2600) {
          midBandEnergy += powerSpec[k];
        } else if (freq >= 2600 && freq <= 6800) {
          highBandEnergy += powerSpec[k];
        }
      }

      final melFrame = Float32List(numMelBins);
      for (var m = 0; m < numMelBins; m++) {
        var energy = 1e-6;
        final weights = filterbank[m];
        for (var k = 0; k < specBins; k++) {
          final w = weights[k];
          if (w > 0) energy += w * powerSpec[k];
        }
        final logVal = log(energy);
        melFrame[m] = logVal;
        meanProfile[m] += logVal;
      }
      frames.add(melFrame);
    }

    if (frames.isNotEmpty) {
      for (var m = 0; m < numMelBins; m++) {
        meanProfile[m] /= frames.length;
      }
    }

    final totalBand = lowBandEnergy + midBandEnergy + highBandEnergy + 1e-9;
    final impulsiveness = _computeImpulsiveness(frameEnergies);

    return LogMelResult(
      frames: frames,
      meanProfile: meanProfile,
      impulsiveness: impulsiveness,
      highFreqRatio: highBandEnergy / totalBand,
      midFreqRatio: midBandEnergy / totalBand,
      lowRpmRatio: lowBandEnergy / totalBand,
    );
  }

  static double cosineDistance(Float32List a, Float32List b) {
    if (a.length != b.length || a.isEmpty) return 0;
    var dot = 0.0;
    var normA = 0.0;
    var normB = 0.0;
    for (var i = 0; i < a.length; i++) {
      dot += a[i] * b[i];
      normA += a[i] * a[i];
      normB += b[i] * b[i];
    }
    final denom = sqrt(normA) * sqrt(normB);
    if (denom <= 1e-9) return 0;
    return (1.0 - (dot / denom)).clamp(0.0, 2.0);
  }

  static double _computeImpulsiveness(List<double> energies) {
    if (energies.length < 4) return 0;
    final mean = energies.reduce((a, b) => a + b) / energies.length;
    if (mean <= 1e-9) return 0;
    final sorted = [...energies]..sort();
    final p95 = sorted[(sorted.length * 0.95).floor().clamp(0, sorted.length - 1)];
    final median = sorted[sorted.length ~/ 2] + 1e-9;
    return (p95 / median).clamp(1.0, 25.0);
  }

  static Float64List _buildHannWindow(int size) {
    final w = Float64List(size);
    for (var i = 0; i < size; i++) {
      w[i] = 0.5 * (1.0 - cos((2.0 * pi * i) / (size - 1)));
    }
    return w;
  }

  static List<Float64List> _buildMelFilterbank({
    required int sampleRate,
    required int fftSize,
    required int numMelBins,
    required double fMin,
    required double fMax,
  }) {
    double hzToMel(double hz) => 2595.0 * log(1.0 + hz / 700.0) / ln10;
    double melToHz(double mel) => 700.0 * (pow(10.0, mel / 2595.0) - 1.0);

    final melMin = hzToMel(fMin);
    final melMax = hzToMel(fMax);
    final melPoints = List<double>.generate(
      numMelBins + 2,
      (i) => melMin + (melMax - melMin) * i / (numMelBins + 1),
    );
    final binPoints = melPoints
        .map((m) => ((fftSize + 1) * melToHz(m) / sampleRate).floor())
        .toList();

    final specBins = fftSize ~/ 2 + 1;
    final bank = List.generate(numMelBins, (_) => Float64List(specBins));

    for (var m = 1; m <= numMelBins; m++) {
      final left = binPoints[m - 1];
      final center = binPoints[m];
      final right = binPoints[m + 1];
      for (var k = max(0, left); k < min(specBins, center); k++) {
        if (center > left) {
          bank[m - 1][k] = (k - left) / (center - left);
        }
      }
      for (var k = max(0, center); k < min(specBins, right); k++) {
        if (right > center) {
          bank[m - 1][k] = (right - k) / (right - center);
        }
      }
    }
    return bank;
  }

  static void _fftInPlace(Float64List real, Float64List imag) {
    final n = real.length;
    var j = 0;
    for (var i = 1; i < n; i++) {
      var bit = n >> 1;
      while ((j & bit) != 0) {
        j ^= bit;
        bit >>= 1;
      }
      j ^= bit;
      if (i < j) {
        final tr = real[i];
        final ti = imag[i];
        real[i] = real[j];
        imag[i] = imag[j];
        real[j] = tr;
        imag[j] = ti;
      }
    }

    for (var len = 2; len <= n; len <<= 1) {
      final angle = -2.0 * pi / len;
      final wLenCos = cos(angle);
      final wLenSin = sin(angle);
      for (var i = 0; i < n; i += len) {
        var wCos = 1.0;
        var wSin = 0.0;
        final half = len >> 1;
        for (var k = 0; k < half; k++) {
          final evenIdx = i + k;
          final oddIdx = evenIdx + half;
          final oddR = real[oddIdx] * wCos - imag[oddIdx] * wSin;
          final oddI = real[oddIdx] * wSin + imag[oddIdx] * wCos;
          real[oddIdx] = real[evenIdx] - oddR;
          imag[oddIdx] = imag[evenIdx] - oddI;
          real[evenIdx] += oddR;
          imag[evenIdx] += oddI;
          final nextCos = wCos * wLenCos - wSin * wLenSin;
          wSin = wCos * wLenSin + wSin * wLenCos;
          wCos = nextCos;
        }
      }
    }
  }
}
