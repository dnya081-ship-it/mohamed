import 'dart:io';

import 'package:flutter/painting.dart';

ImageProvider? localFileImageProvider(String path) {
  final file = File(path);
  if (!file.existsSync()) return null;
  return FileImage(file);
}
