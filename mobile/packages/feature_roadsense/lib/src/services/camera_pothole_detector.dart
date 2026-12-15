import 'package:camera/camera.dart';

/// Privacy-safe on-device pothole detector over camera Y-plane luminance only.
/// Frames are analyzed in memory and discarded immediately; no images, faces,
/// or number plates are ever persisted or transmitted.
class CameraPotholeDetector {
  DateTime _lastAnalyzed = DateTime.fromMillisecondsSinceEpoch(0);

  /// Returns a pothole severity score in [0.0, 1.0] if a sharp dark road-patch
  /// contrast dip is observed in the lower road region, or null otherwise.
  double? analyzeFrameAndDiscard(CameraImage image) {
    final now = DateTime.now();
    if (now.difference(_lastAnalyzed).inMilliseconds < 900) {
      return null;
    }
    _lastAnalyzed = now;

    if (image.planes.isEmpty) return null;
    final yPlane = image.planes.first.bytes;
    final width = image.width;
    final height = image.height;
    if (width <= 0 || height <= 0 || yPlane.isEmpty) return null;

    // Inspect only the bottom 40% road-surface strip to ignore windshields/faces.
    final startRow = (height * 0.60).floor();
    final stepX = (width / 32).ceil().clamp(1, 32);
    final stepY = ((height - startRow) / 16).ceil().clamp(1, 16);

    var sum = 0.0;
    var count = 0;
    var darkCount = 0;

    for (var y = startRow; y < height; y += stepY) {
      final rowOffset = y * image.planes.first.bytesPerRow;
      for (var x = 0; x < width; x += stepX) {
        final idx = rowOffset + x;
        if (idx >= yPlane.length) continue;
        final lum = yPlane[idx];
        sum += lum;
        count++;
        if (lum < 48) darkCount++;
      }
    }

    if (count < 20) return null;
    final meanLum = sum / count;
    final darkRatio = darkCount / count;

    // Sharp localized dark patch on a lit road surface suggests a pothole/cut.
    if (meanLum > 75 && darkRatio >= 0.14 && darkRatio <= 0.55) {
      return (darkRatio * 1.4).clamp(0.35, 0.90);
    }
    return null;
  }
}
