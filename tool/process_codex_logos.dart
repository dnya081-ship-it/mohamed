// ignore_for_file: avoid_print
/// Clean ONLY `logo.png` white-matte fringe. Other Codex assets are already clean.
///
/// Run: dart run tool/process_codex_logos.dart
library;

import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const _brandR = 0xDF;
const _brandG = 0x0B;
const _brandB = 0x6E;

void main() {
  final backupDir = Directory('images/_backup_pre_halo_fix');
  if (!backupDir.existsSync()) backupDir.createSync(recursive: true);

  final bak = File('images/_backup_pre_halo_fix/logo.png');
  final live = File('images/logo.png');
  if (!bak.existsSync() && live.existsSync()) {
    bak.writeAsBytesSync(live.readAsBytesSync());
  }

  final src = img.decodeImage(bak.readAsBytesSync());
  if (src == null) {
    stderr.writeln('Cannot decode backup logo.png');
    exit(1);
  }

  final cleaned = _trimTransparent(_cleanMagenta(src), pad: 6);
  live.writeAsBytesSync(img.encodePng(cleaned, level: 6));
  print('OK logo.png ${cleaned.width}x${cleaned.height}');

  _writePreviews();
  _stats('logo.png');
  _stats('codex_mark_o.png');
  _stats('codex_wordmark_white.png');
  print('Done. mark_o / wordmark / illustration left as original clean assets.');
}

img.Image _cleanMagenta(img.Image src) {
  final out = img.Image(width: src.width, height: src.height, numChannels: 4);
  for (var y = 0; y < src.height; y++) {
    for (var x = 0; x < src.width; x++) {
      final p = src.getPixel(x, y);
      var r = p.r.toInt(), g = p.g.toInt(), b = p.b.toInt(), a = p.a.toInt();
      if (a < 4 || (r <= 28 && g <= 28 && b <= 28)) {
        out.setPixelRgba(x, y, 0, 0, 0, 0);
        continue;
      }

      final luma = _luma(r, g, b);
      final pinkish = _isPinkish(r, g, b);
      final desat = (r - g).abs() < 48 && (r - b).abs() < 48;

      if (luma >= 200 && desat && !pinkish) {
        out.setPixelRgba(x, y, 0, 0, 0, 0);
        continue;
      }

      final looksWhiteMatted = pinkish &&
          (g > 40 || b > 150 || luma > 130 || math.min(r, math.min(g, b)) > 45);

      if (looksWhiteMatted) {
        final rec = _unmatteAgainstWhite(r, g, b);
        a = ((a / 255.0) * rec.$4 * 255.0).round().clamp(0, 255);
        if (a < 12) {
          out.setPixelRgba(x, y, 0, 0, 0, 0);
        } else {
          out.setPixelRgba(x, y, rec.$1, rec.$2, rec.$3, a);
        }
        continue;
      }

      if (pinkish) {
        out.setPixelRgba(x, y, r, g, b, a < 32 ? 255 : a);
        continue;
      }

      if (luma > 160 && desat) {
        out.setPixelRgba(x, y, 0, 0, 0, 0);
        continue;
      }

      out.setPixelRgba(x, y, r, g, b, a < 32 ? 255 : a);
    }
  }

  var cleaned = _removeLightFringeNeighbors(out);
  cleaned = _snapNearBrand(cleaned);
  return cleaned;
}

(int, int, int, double) _unmatteAgainstWhite(int r, int g, int b) {
  double? aFrom(int obs, int brand) {
    final denom = 255 - brand;
    if (denom <= 0) return null;
    return ((255 - obs) / denom).clamp(0.0, 1.0);
  }

  final candidates = <double>[
    ?aFrom(r, _brandR),
    ?aFrom(g, _brandG),
    ?aFrom(b, _brandB),
  ]..sort();
  if (candidates.isEmpty) return (r, g, b, 1);
  final a = candidates[candidates.length ~/ 2];
  if (a < 0.04) return (0, 0, 0, 0);

  int recover(int obs) =>
      (((obs - 255 * (1 - a)) / a).round()).clamp(0, 255);

  var rr = recover(r), gg = recover(g), bb = recover(b);
  if (a > 0.85) {
    rr = ((rr * 0.25) + (_brandR * 0.75)).round().clamp(0, 255);
    gg = ((gg * 0.25) + (_brandG * 0.75)).round().clamp(0, 255);
    bb = ((bb * 0.25) + (_brandB * 0.75)).round().clamp(0, 255);
  }
  return (rr, gg, bb, a);
}

img.Image _snapNearBrand(img.Image src) {
  final out = img.Image.from(src);
  for (var y = 0; y < src.height; y++) {
    for (var x = 0; x < src.width; x++) {
      final p = src.getPixel(x, y);
      if (p.a.toInt() < 200) continue;
      final r = p.r.toInt(), g = p.g.toInt(), b = p.b.toInt();
      if (!_isPinkish(r, g, b)) continue;
      final dist =
          (r - _brandR).abs() + (g - _brandG).abs() + (b - _brandB).abs();
      if (dist < 90) {
        out.setPixelRgba(x, y, _brandR, _brandG, _brandB, 255);
      }
    }
  }
  return out;
}

img.Image _removeLightFringeNeighbors(img.Image src) {
  final out = img.Image.from(src);
  for (var y = 1; y < src.height - 1; y++) {
    for (var x = 1; x < src.width - 1; x++) {
      final p = src.getPixel(x, y);
      if (p.a.toInt() < 8) continue;
      final r = p.r.toInt(), g = p.g.toInt(), b = p.b.toInt();
      final luma = _luma(r, g, b);
      final pinkish = _isPinkish(r, g, b);
      final desat = (r - g).abs() < 50 && (r - b).abs() < 50;
      if (!(luma >= 185 && desat && !pinkish)) continue;
      var nearClear = false;
      for (var dy = -2; dy <= 2 && !nearClear; dy++) {
        for (var dx = -2; dx <= 2; dx++) {
          final nx = x + dx, ny = y + dy;
          if (nx < 0 || ny < 0 || nx >= src.width || ny >= src.height) continue;
          if (src.getPixel(nx, ny).a.toInt() < 12) {
            nearClear = true;
            break;
          }
        }
      }
      if (nearClear) out.setPixelRgba(x, y, 0, 0, 0, 0);
    }
  }
  return out;
}

bool _isPinkish(int r, int g, int b) =>
    r > 100 && r > g + 18 && r > b + 8 && g < 190;

double _luma(int r, int g, int b) =>
    0.2126 * r + 0.7152 * g + 0.0722 * b;

img.Image _trimTransparent(img.Image src, {int pad = 4}) {
  var minX = src.width, minY = src.height, maxX = 0, maxY = 0, found = false;
  for (var y = 0; y < src.height; y++) {
    for (var x = 0; x < src.width; x++) {
      if (src.getPixel(x, y).a.toInt() > 8) {
        found = true;
        minX = math.min(minX, x);
        minY = math.min(minY, y);
        maxX = math.max(maxX, x);
        maxY = math.max(maxY, y);
      }
    }
  }
  if (!found) return src;
  minX = math.max(0, minX - pad);
  minY = math.max(0, minY - pad);
  maxX = math.min(src.width - 1, maxX + pad);
  maxY = math.min(src.height - 1, maxY + pad);
  return img.copyCrop(
    src,
    x: minX,
    y: minY,
    width: maxX - minX + 1,
    height: maxY - minY + 1,
  );
}

void _writePreviews() {
  final dir = Directory('images/_previews')..createSync(recursive: true);
  for (final name in ['logo.png', 'codex_mark_o.png', 'codex_wordmark_white.png']) {
    final logo = img.decodeImage(File('images/$name').readAsBytesSync());
    if (logo == null) continue;
    final base = name.replaceAll('.png', '');
    for (final e in [
      ('black', img.ColorRgba8(0, 0, 0, 255)),
      ('dark', img.ColorRgba8(15, 23, 42, 255)),
      ('gray', img.ColorRgba8(100, 116, 139, 255)),
      ('light', img.ColorRgba8(255, 255, 255, 255)),
    ]) {
      final pad = 32;
      final bg = img.Image(
        width: logo.width + pad * 2,
        height: logo.height + pad * 2,
        numChannels: 4,
      )..clear(e.$2);
      img.compositeImage(bg, logo, dstX: pad, dstY: pad);
      File('${dir.path}/${base}_${e.$1}.png').writeAsBytesSync(img.encodePng(bg));
    }
  }

  // logo before/after
  final before =
      img.decodeImage(File('images/_backup_pre_halo_fix/logo.png').readAsBytesSync())!;
  final after = img.decodeImage(File('images/logo.png').readAsBytesSync())!;
  final w = math.max(before.width, after.width) + 48;
  final canvas = img.Image(
    width: w,
    height: before.height + after.height + 80,
    numChannels: 4,
  )..clear(img.ColorRgba8(15, 23, 42, 255));
  img.compositeImage(canvas, before, dstX: (w - before.width) ~/ 2, dstY: 20);
  img.compositeImage(
    canvas,
    after,
    dstX: (w - after.width) ~/ 2,
    dstY: before.height + 50,
  );
  for (var x = 16; x < 80; x++) {
    canvas.setPixelRgba(x, 12, 255, 70, 70, 255);
    canvas.setPixelRgba(x, before.height + 42, 70, 220, 120, 255);
  }
  File('images/_previews/logo_before_after_dark.png')
      .writeAsBytesSync(img.encodePng(canvas));
}

void _stats(String name) {
  final im = img.decodeImage(File('images/$name').readAsBytesSync())!;
  var clear = 0, fringe = 0;
  for (final p in im) {
    final a = p.a.toInt();
    if (a == 0) {
      clear++;
      continue;
    }
    if (name.contains('wordmark')) continue;
    final r = p.r.toInt(), g = p.g.toInt(), b = p.b.toInt();
    final luma = _luma(r, g, b);
    final pinkish = _isPinkish(r, g, b);
    final desat = (r - g).abs() < 40 && (r - b).abs() < 40;
    if (luma > 200 && desat && !pinkish) fringe++;
  }
  print('STAT $name ${im.width}x${im.height} clear=$clear fringe=$fringe');
}
