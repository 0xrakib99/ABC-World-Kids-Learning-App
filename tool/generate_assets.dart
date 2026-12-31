// Generate ABC World icon PNGs, sound WAVs and subset Noto fonts
// (binaries do not travel in the git snapshot push).
// Run from project root:  dart run tool/generate_assets.dart
import 'dart:io';
import 'dart:math' as math;
import 'dart:convert';
import 'dart:typed_data';
import 'font_data.dart';

void main() {
  final root = File(Platform.script.toFilePath()).parent.parent.path;
  const densities = {
    'mdpi': 48,
    'hdpi': 72,
    'xhdpi': 96,
    'xxhdpi': 144,
    'xxxhdpi': 192,
  };
  densities.forEach((name, size) {
    final dir = Directory('$root/android/app/src/main/res/mipmap-$name')
      ..createSync(recursive: true);
    File('${dir.path}/ic_launcher.png').writeAsBytesSync(drawIcon(size));
  });
  final audio = Directory('$root/assets/audio')..createSync(recursive: true);
  tone('${audio.path}/click.wav', [(880, 0.07)]);
  tone('${audio.path}/correct.wav', [(784, 0.1), (1047, 0.16)]);
  tone('${audio.path}/wrong.wav', [(330, 0.14), (262, 0.2)], 0.4);
  tone('${audio.path}/star.wav', [(1047, 0.09), (1319, 0.09), (1568, 0.18)]);
  // Gentle ABC-song-like loop (C C G G A A G ...), soft volume.
  const melody = [
    523,
    523,
    784,
    784,
    880,
    880,
    784,
    698,
    698,
    659,
    659,
    587,
    587,
    523,
  ];
  tone('${audio.path}/music.wav', [
    for (var r = 0; r < 2; r++)
      for (final f in melody) (f, 0.42),
  ], 0.18);
  final fontsDir = Directory('$root/assets/fonts')..createSync(recursive: true);
  fontDataGzipBase64.forEach((name, b64) {
    File(
      '${fontsDir.path}/$name',
    ).writeAsBytesSync(gzip.decode(base64Decode(b64)));
  });
  stdout.writeln('icon + audio + fonts generated');
}

typedef Rgb = (int, int, int);
const bg = (255, 249, 240);
const purple = (139, 92, 246);
const pink = (255, 143, 171);
const blue = (96, 197, 241);
const yellow = (255, 217, 61);
const white = (255, 255, 255);

Uint8List drawIcon(int size) {
  final s = size / 512;
  bool ellipse(num x, num y, num x1, num y1, num x2, num y2) {
    final cx = (x1 + x2) / 2, cy = (y1 + y2) / 2;
    final rx = (x2 - x1) / 2, ry = (y2 - y1) / 2;
    final dx = (x - cx) / rx, dy = (y - cy) / ry;
    return dx * dx + dy * dy <= 1;
  }

  bool rect(num x, num y, num x1, num y1, num x2, num y2) =>
      x >= x1 && x < x2 && y >= y1 && y < y2;
  bool rrect(num x, num y, num x1, num y1, num x2, num y2, num r) {
    if (!rect(x, y, x1, y1, x2, y2)) return false;
    final cx = x < x1 + r ? x1 + r : (x > x2 - r ? x2 - r : x);
    final cy = y < y1 + r ? y1 + r : (y > y2 - r ? y2 - r : y);
    final dx = x - cx, dy = y - cy;
    return dx * dx + dy * dy <= r * r;
  }

  bool poly(num x, num y, List<(num, num)> pts) {
    var inside = false;
    for (var i = 0, j = pts.length - 1; i < pts.length; j = i++) {
      final (xi, yi) = pts[i];
      final (xj, yj) = pts[j];
      if ((yi > y) != (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) {
        inside = !inside;
      }
    }
    return inside;
  }

  Rgb pixel(num px, num py) {
    final x = px / s, y = py / s;
    var c = bg;
    // Sun
    if (ellipse(x, y, 396, 36, 476, 116)) {
      c = yellow;
    }
    // Three letter blocks
    if (rrect(x, y, 36, 150, 176, 330, 34)) c = purple; // A block
    if (rrect(x, y, 186, 110, 326, 290, 34)) c = pink; // B block
    if (rrect(x, y, 336, 150, 476, 330, 34)) c = blue; // C block
    // A shape (white)
    if (poly(x, y, [
      (106, 185),
      (70, 300),
      (94, 300),
      (106, 262),
      (118, 300),
      (142, 300),
    ])) {
      c = white;
    }
    if (rect(x, y, 88, 258, 124, 272)) {
      c = white;
    }
    // B shape (white): stem + two bumps
    if (rect(x, y, 222, 145, 246, 258)) {
      c = white;
    }
    if (ellipse(x, y, 238, 145, 292, 202)) {
      c = white;
    }
    if (ellipse(x, y, 238, 198, 298, 258)) {
      c = white;
    }
    if (ellipse(x, y, 248, 160, 276, 188)) {
      c = pink;
    }
    if (ellipse(x, y, 248, 214, 280, 244)) {
      c = pink;
    }
    // C shape (white ring with gap)
    if (ellipse(x, y, 364, 182, 448, 300)) {
      c = white;
    }
    if (ellipse(x, y, 386, 204, 448, 278)) {
      c = blue;
    }
    if (rect(x, y, 414, 222, 460, 260)) {
      c = blue;
    }
    // Ground dots
    if (ellipse(x, y, 70, 380, 110, 420)) {
      c = pink;
    }
    if (ellipse(x, y, 236, 400, 276, 440)) {
      c = yellow;
    }
    if (ellipse(x, y, 402, 380, 442, 420)) {
      c = purple;
    }
    return c;
  }

  final raw = BytesBuilder();
  for (var y = 0; y < size; y++) {
    raw.addByte(0);
    for (var x = 0; x < size; x++) {
      final (r, g, b) = pixel(x + 0.5, y + 0.5);
      raw.add([r, g, b]);
    }
  }
  final ihdr = ByteData(13)
    ..setUint32(0, size)
    ..setUint32(4, size)
    ..setUint8(8, 8)
    ..setUint8(9, 2);
  return (BytesBuilder()
        ..add([137, 80, 78, 71, 13, 10, 26, 10])
        ..add(chunk('IHDR', ihdr.buffer.asUint8List()))
        ..add(chunk('IDAT', ZLibEncoder().convert(raw.toBytes())))
        ..add(chunk('IEND', const [])))
      .toBytes();
}

Uint8List chunk(String type, List<int> data) {
  final body = [...type.codeUnits, ...data];
  final out = ByteData(4 + body.length + 4)
    ..setUint32(0, data.length)
    ..setUint32(4 + body.length, crc32(body));
  final bytes = out.buffer.asUint8List();
  bytes.setRange(4, 4 + body.length, body);
  return bytes;
}

int crc32(List<int> data) {
  var crc = 0xFFFFFFFF;
  for (final byte in data) {
    crc ^= byte;
    for (var i = 0; i < 8; i++) {
      crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}

void tone(String path, List<(int, double)> notes, [double volume = 0.5]) {
  const rate = 44100; // standard rate: Android + web দুটোতেই চলে
  final samples = <int>[];
  for (final (freq, dur) in notes) {
    final n = (rate * dur).round();
    for (var i = 0; i < n; i++) {
      final env = 1 - i / n;
      samples.add(
        (32767 * volume * env * math.sin(2 * math.pi * freq * i / rate))
            .round(),
      );
    }
  }
  final data = ByteData(samples.length * 2);
  for (var i = 0; i < samples.length; i++) {
    data.setInt16(i * 2, samples[i], Endian.little);
  }
  final header = ByteData(44);
  void str(int offset, String v) => header.buffer.asUint8List().setRange(
    offset,
    offset + v.length,
    v.codeUnits,
  );
  str(0, 'RIFF');
  header.setUint32(4, 36 + data.lengthInBytes, Endian.little);
  str(8, 'WAVEfmt ');
  header.setUint32(16, 16, Endian.little);
  header.setUint16(20, 1, Endian.little);
  header.setUint16(22, 1, Endian.little);
  header.setUint32(24, rate, Endian.little);
  header.setUint32(28, rate * 2, Endian.little);
  header.setUint16(32, 2, Endian.little);
  header.setUint16(34, 16, Endian.little);
  str(36, 'data');
  header.setUint32(40, data.lengthInBytes, Endian.little);
  File(path).writeAsBytesSync([
    ...header.buffer.asUint8List(),
    ...data.buffer.asUint8List(),
  ]);
}
