// ignore_for_file: avoid_print
import 'dart:io';
import 'package:image/image.dart' as img;

void main(List<String> args) {
  final path = args.isEmpty ? 'images/logo.png' : args.first;
  final bytes = File(path).readAsBytesSync();
  final im = img.decodeImage(bytes)!;
  print('$path ${im.width}x${im.height} channels=${im.numChannels}');
  var opaque = 0, clear = 0, semi = 0, whiteOpaque = 0, lightFringe = 0;
  var minA = 255, maxA = 0;
  for (final p in im) {
    final a = p.a.toInt();
    final r = p.r.toInt(), g = p.g.toInt(), b = p.b.toInt();
    if (a == 0) {
      clear++;
      continue;
    }
    if (a < 255) semi++;
    if (a == 255) opaque++;
    minA = a < minA ? a : minA;
    maxA = a > maxA ? a : maxA;
    final luma = 0.2126 * r + 0.7152 * g + 0.0722 * b;
    if (r > 245 && g > 245 && b > 245 && a > 200) whiteOpaque++;
    if (luma > 200 && (r - g).abs() < 40 && (r - b).abs() < 40 && a > 10) {
      lightFringe++;
    }
  }
  print(
    'clear=$clear opaque=$opaque semi=$semi whiteOpaque=$whiteOpaque '
    'lightFringe=$lightFringe alphaRange=$minA..$maxA',
  );
}
