import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

/// A photo of the phone for a screen. Null when it has left the phone.
ImageProvider? photoImage(String? path) =>
    path == null ? null : FileImage(File(path));

/// True when the whole picture is there and a screen can show it. A JPEG cut
/// in the middle still opens, half grey: its last two bytes tell.
Future<bool> isWholePhoto(Uint8List bytes) async {
  if (bytes.length < 4 || bytes[0] != 0xFF || bytes[1] != 0xD8) return false;
  if (bytes[bytes.length - 2] != 0xFF || bytes.last != 0xD9) return false;
  try {
    // Small: enough to know, and light for a cheap phone.
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 64);
    (await codec.getNextFrame()).image.dispose();
    codec.dispose();
    return true;
  } on Exception {
    return false;
  }
}
