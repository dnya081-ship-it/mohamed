// ignore_for_file: avoid_print
import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  final before = img.decodeImage(
    File('images/_backup_pre_halo_fix/logo.png').readAsBytesSync(),
  )!;
  final after =
      img.decodeImage(File('images/logo.png').readAsBytesSync())!;

  img.Image plate(img.Image logo, img.ColorRgba8 bg) {
    final canvas = img.Image(
      width: 980,
      height: 320,
      numChannels: 4,
    )..clear(bg);
    final x = (canvas.width - logo.width) ~/ 2;
    final y = (canvas.height - logo.height) ~/ 2;
    img.compositeImage(canvas, logo, dstX: x, dstY: y);
    return canvas;
  }

  final dark = img.ColorRgba8(15, 23, 42, 255);
  final light = img.ColorRgba8(255, 255, 255, 255);

  final pairDark = img.Image(width: 980, height: 680, numChannels: 4)
    ..clear(dark);
  img.compositeImage(pairDark, plate(before, dark), dstY: 10);
  img.compositeImage(pairDark, plate(after, dark), dstY: 350);
  // Simple labels via thin bars: top=before, bottom=after
  for (var x = 20; x < 120; x++) {
    pairDark.setPixelRgba(x, 20, 255, 80, 80, 255);
    pairDark.setPixelRgba(x, 360, 80, 220, 120, 255);
  }

  final pairLight = img.Image(width: 980, height: 680, numChannels: 4)
    ..clear(light);
  img.compositeImage(pairLight, plate(before, light), dstY: 10);
  img.compositeImage(pairLight, plate(after, light), dstY: 350);
  for (var x = 20; x < 120; x++) {
    pairLight.setPixelRgba(x, 20, 200, 40, 40, 255);
    pairLight.setPixelRgba(x, 360, 20, 160, 80, 255);
  }

  Directory('images/_previews').createSync(recursive: true);
  File('images/_previews/logo_before_after_dark.png')
      .writeAsBytesSync(img.encodePng(pairDark));
  File('images/_previews/logo_before_after_light.png')
      .writeAsBytesSync(img.encodePng(pairLight));
  print('Wrote images/_previews/logo_before_after_{dark,light}.png');
  print('Red bar = before · Green bar = after');
}
