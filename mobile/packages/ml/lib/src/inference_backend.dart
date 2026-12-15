/// Hardware acceleration delegate preference for LiteRT/TFLite inference.
enum InferenceDelegate {
  nnapi,
  gpu,
  cpu,
}

/// Captures runtime inference metadata for the Perf instrumentation screen.
class InferenceResult<T> {
  const InferenceResult({
    required this.output,
    required this.latencyMs,
    required this.delegateUsed,
  });

  final T output;
  final double latencyMs;
  final InferenceDelegate delegateUsed;
}

/// Audio DSP configuration constants matching EchoGuard training pipeline.
class AudioSpectrogramConfig {
  static const int sampleRateHz = 16000;
  static const int windowSeconds = 4;
  static const int numSamples = sampleRateHz * windowSeconds;
  static const int fftSize = 512;
  static const int hopLength = 160;
  static const int numMelBins = 64;
}
