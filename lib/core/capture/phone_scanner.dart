import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:zxing2/qrcode.dart';

import 'phone_camera.dart';
import 'ports.dart';

/// Reads the image of the office with the ordinary algorithm of ZXing, on the
/// phone: no model and nothing sent out (D160).
class PhoneScanner implements ScannerPort {
  /// Small pictures, a few times a second: enough for an image held in front of
  /// the phone, and light for an old one.
  static const _pause = Duration(milliseconds: 250);

  CameraController? _controller;
  bool _reading = false;

  @override
  Future<CameraAnswer> open(ValueChanged<String> onFound) async {
    await close();
    final (answer, controller) = await openBackCamera(
      ResolutionPreset.medium,
      ImageFormatGroup.yuv420,
    );
    _controller = controller;
    if (controller == null) return answer;
    try {
      await controller.startImageStream(
        (image) => unawaited(_read(controller, image, onFound)),
      );
      return answer;
    } on CameraException {
      await close();
      return CameraAnswer.missing;
    }
  }

  Future<void> _read(
    CameraController from,
    CameraImage image,
    ValueChanged<String> onFound,
  ) async {
    if (_reading) return;
    _reading = true;
    final light = image.planes.first;
    final text = await compute(
      readSquares,
      GreyPicture(
        bytes: light.bytes,
        rowLength: light.bytesPerRow,
        width: image.width,
        height: image.height,
      ),
    );
    if (text != null && identical(from, _controller)) onFound(text);
    await Future<void>.delayed(_pause);
    _reading = false;
  }

  @override
  Widget preview() => CameraPreview(_controller!);

  @override
  Future<void> close() async {
    final controller = _controller;
    _controller = null;
    await controller?.dispose();
  }
}

/// The light of each point, line after line.
@immutable
class GreyPicture {
  const GreyPicture({
    required this.bytes,
    required this.rowLength,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;

  /// A camera may leave unused bytes at the end of a line.
  final int rowLength;
  final int width;
  final int height;
}

/// The text of the QR image in the picture. Null when there is none.
String? readSquares(GreyPicture picture) {
  final source = _Light(picture);
  try {
    return QRCodeReader().decode(BinaryBitmap(HybridBinarizer(source))).text;
  } on ReaderException {
    return null;
  }
}

class _Light extends LuminanceSource {
  _Light(this.picture) : super(picture.width, picture.height);

  final GreyPicture picture;

  @override
  Int8List getRow(int y, Int8List? row) {
    final line = row != null && row.length >= width ? row : Int8List(width);
    final from = y * picture.rowLength;
    return line..setRange(0, width, Int8List.sublistView(picture.bytes, from));
  }

  @override
  Int8List getMatrix() {
    final all = Int8List(width * height);
    for (var y = 0; y < height; y++) {
      final from = y * picture.rowLength;
      all.setRange(
        y * width,
        (y + 1) * width,
        Int8List.sublistView(picture.bytes, from),
      );
    }
    return all;
  }
}
