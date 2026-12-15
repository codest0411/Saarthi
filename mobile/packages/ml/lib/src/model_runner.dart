import 'inference_backend.dart';

/// Contract for all on-device models (EchoGuard audio, RoadSense bump/vision).
abstract class ModelRunner<Input, Output> {
  Future<void> initialize({
    InferenceDelegate preferredDelegate = InferenceDelegate.nnapi,
  });

  Future<InferenceResult<Output>> predict(Input input);

  Future<void> dispose();
}
