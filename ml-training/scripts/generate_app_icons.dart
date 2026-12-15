import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

/// Generates anti-aliased custom Saarthi Android launcher PNG icons and adaptive XML.
void main() {
  final targets = <(String, int, bool)>[
    ('mobile/android/app/src/main/res/mipmap-mdpi/ic_launcher.png', 48, false),
    ('mobile/android/app/src/main/res/mipmap-hdpi/ic_launcher.png', 72, false),
    ('mobile/android/app/src/main/res/mipmap-xhdpi/ic_launcher.png', 96, false),
    ('mobile/android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png', 144, false),
    ('mobile/android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png', 192, false),
    ('mobile/android/app/src/main/res/drawable/ic_launcher_foreground.png', 432, true),
  ];

  for (final (path, size, transparentBg) in targets) {
    final file = File(path);
    file.parent.createSync(recursive: true);
    final rgba = _renderSaarthiIcon(size, transparentBg: transparentBg);
    file.writeAsBytesSync(_encodePng(size, size, rgba));
  }

  final adaptiveXml = File(
    'mobile/android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml',
  );
  adaptiveXml.parent.createSync(recursive: true);
  adaptiveXml.writeAsStringSync('''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
''');

  final colorsXml = File(
    'mobile/android/app/src/main/res/values/colors.xml',
  );
  colorsXml.parent.createSync(recursive: true);
  colorsXml.writeAsStringSync('''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#0B101B</color>
</resources>
''');

  stdout.writeln('Generated custom Saarthi launcher icons and adaptive icon config.');
}

Uint8List _renderSaarthiIcon(int size, {required bool transparentBg}) {
  final rgba = Uint8List(size * size * 4);
  const ss = 2; // 2x2 supersampling per pixel for clean edges

  for (var py = 0; py < size; py++) {
    for (var px = 0; px < size; px++) {
      var accR = 0.0, accG = 0.0, accB = 0.0, accA = 0.0;
      for (var sy = 0; sy < ss; sy++) {
        for (var sx = 0; sx < ss; sx++) {
          final nx = ((px + (sx + 0.5) / ss) / size) * 2.0 - 1.0;
          final ny = ((py + (sy + 0.5) / ss) / size) * 2.0 - 1.0;
          final c = _samplePixel(nx, ny, transparentBg: transparentBg);
          accR += c.$1;
          accG += c.$2;
          accB += c.$3;
          accA += c.$4;
        }
      }
      final idx = (py * size + px) * 4;
      const samples = ss * ss;
      rgba[idx] = (accR / samples).round().clamp(0, 255);
      rgba[idx + 1] = (accG / samples).round().clamp(0, 255);
      rgba[idx + 2] = (accB / samples).round().clamp(0, 255);
      rgba[idx + 3] = (accA / samples).round().clamp(0, 255);
    }
  }
  return rgba;
}

(double, double, double, double) _samplePixel(
  double x,
  double y, {
  required bool transparentBg,
}) {
  // Scale down slightly for adaptive icon safe zone (66% inner area)
  final scale = transparentBg ? 1.38 : 1.08;
  final sx = x * scale;
  final sy = y * scale;
  final r = sqrt(sx * sx + sy * sy);

  // Base background: deep obsidian gradient (#0B101B -> #17233D)
  var br = 11.0 + (1.0 - (y + 1.0) * 0.5) * 14.0;
  var bg = 16.0 + (1.0 - (y + 1.0) * 0.5) * 20.0;
  var bb = 27.0 + (1.0 - (y + 1.0) * 0.5) * 34.0;
  var ba = transparentBg ? 0.0 : 255.0;

  if (!transparentBg) {
    // Rounded squircle mask for legacy launcher icons
    final ax = x.abs();
    final ay = y.abs();
    const corner = 0.62;
    if (ax > corner && ay > corner) {
      final dx = ax - corner;
      final dy = ay - corner;
      if (sqrt(dx * dx + dy * dy) > (1.0 - corner)) {
        return (0, 0, 0, 0);
      }
    }
  }

  // Soft radial glow behind emblem
  if (r < 0.92) {
    final glow = (1.0 - r / 0.92) * 0.35;
    br += glow * 40;
    bg += glow * 70;
    bb += glow * 90;
  }

  // Dark metallic cockpit disc inside ring
  if (r < 0.72) {
    br = 15.0;
    bg = 24.0;
    bb = 44.0;
    ba = 255.0;
  }

  // Outer dual-tone Marigold (#FF8C24) -> Mint Teal (#2DD4BF) ring
  if (r >= 0.65 && r <= 0.78) {
    final t = ((sx - sy) * 0.5 + 0.5).clamp(0.0, 1.0);
    final rr = 255.0 * (1.0 - t) + 45.0 * t;
    final gg = 140.0 * (1.0 - t) + 212.0 * t;
    final bb2 = 36.0 * (1.0 - t) + 191.0 * t;
    return (rr, gg, bb2, 255.0);
  }

  // Acoustic sonar arc at top-outer edge
  if (r >= 0.84 && r <= 0.89 && sy < 0.2) {
    return (45.0, 212.0, 191.0, 220.0);
  }

  // Highway lanes in lower half (Marigold)
  if (sy >= 0.02 && sy <= 0.52) {
    final laneOffset = 0.06 + (sy - 0.02) * 0.55;
    final dLeft = (sx + laneOffset).abs();
    final dRight = (sx - laneOffset).abs();
    if (dLeft < 0.045 || dRight < 0.045) {
      return (255.0, 152.0, 56.0, 255.0);
    }
  }

  // VaaniKhata 5-bar voice crest in upper half
  const barX = [-0.28, -0.14, 0.0, 0.14, 0.28];
  const barH = [0.10, 0.20, 0.29, 0.20, 0.10];
  for (var i = 0; i < barX.length; i++) {
    final dx = (sx - barX[i]).abs();
    final dy = (sy + 0.20).abs();
    if (dx <= 0.036 && dy <= barH[i]) {
      if (i == 2) {
        return (255.0, 179.0, 71.0, 255.0); // Center marigold glow
      }
      return (45.0, 212.0, 191.0, 255.0); // Teal side bars
    }
  }

  return (br, bg, bb, ba);
}

Uint8List _encodePng(int width, int height, Uint8List rgba) {
  final raw = BytesBuilder(copy: false);
  for (var y = 0; y < height; y++) {
    raw.addByte(0); // Filter type 0 (None)
    final rowStart = y * width * 4;
    raw.add(rgba.sublist(rowStart, rowStart + width * 4));
  }
  final compressed = zlib.encode(raw.takeBytes());

  final out = BytesBuilder(copy: false);
  out.add([137, 80, 78, 71, 13, 10, 26, 10]); // PNG signature

  void writeChunk(String type, List<int> data) {
    final len = ByteData(4)..setUint32(0, data.length, Endian.big);
    out.add(len.buffer.asUint8List());
    final typeBytes = type.codeUnits;
    out.add(typeBytes);
    out.add(data);
    final crc = _crc32([...typeBytes, ...data]);
    final crcBytes = ByteData(4)..setUint32(0, crc, Endian.big);
    out.add(crcBytes.buffer.asUint8List());
  }

  final ihdr = ByteData(13)
    ..setUint32(0, width, Endian.big)
    ..setUint32(4, height, Endian.big)
    ..setUint8(8, 8) // bit depth
    ..setUint8(9, 6) // color type RGBA
    ..setUint8(10, 0)
    ..setUint8(11, 0)
    ..setUint8(12, 0);
  writeChunk('IHDR', ihdr.buffer.asUint8List());
  writeChunk('IDAT', compressed);
  writeChunk('IEND', const []);
  return out.takeBytes();
}

int _crc32(List<int> data) {
  var crc = 0xffffffff;
  for (final b in data) {
    crc ^= b;
    for (var i = 0; i < 8; i++) {
      final mask = -(crc & 1);
      crc = (crc >>> 1) ^ (0xedb88320 & mask);
    }
  }
  return (~crc) & 0xffffffff;
}
