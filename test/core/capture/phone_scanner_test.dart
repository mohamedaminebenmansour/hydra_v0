import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydra_v0/core/capture/phone_scanner.dart';
import 'package:zxing2/qrcode.dart';

void main() {
  /// The image of the office as a camera sees it: grey, noisy, turned, and with
  /// lines longer than the picture.
  GreyPicture seen(String text, {double turned = 0, int point = 9}) {
    const width = 720;
    const height = 480;
    const rowLength = 768;
    final squares = Encoder.encode(text, ErrorCorrectionLevel.l).matrix!;
    final noise = Random(1);
    // The last line comes without its unused end.
    final bytes = Uint8List(rowLength * (height - 1) + width);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final dx = x - width / 2;
        final dy = y - height / 2;
        final half = squares.width / 2;
        final u = ((dx * cos(turned) + dy * sin(turned)) / point + half)
            .floor();
        final v = ((dy * cos(turned) - dx * sin(turned)) / point + half)
            .floor();
        final dark =
            u >= 0 &&
            v >= 0 &&
            u < squares.width &&
            v < squares.height &&
            squares.get(u, v) == 1;
        bytes[y * rowLength + x] = (dark ? 60 : 190) + noise.nextInt(30);
      }
    }
    return GreyPicture(
      bytes: bytes,
      rowLength: rowLength,
      width: width,
      height: height,
    );
  }

  test('the image of the office is read, straight, turned and small', () {
    const text = 'HYDRA-04827193';
    expect(readSquares(seen(text)), text);
    expect(readSquares(seen(text, turned: 0.4)), text);
    expect(readSquares(seen(text, turned: pi / 2)), text);
    expect(readSquares(seen(text, point: 4)), text);
  });

  test('a picture without a code gives nothing', () {
    final noise = Random(2);
    final bytes = Uint8List.fromList([
      for (var i = 0; i < 720 * 480; i++) noise.nextInt(256),
    ]);
    expect(
      readSquares(
        GreyPicture(bytes: bytes, rowLength: 720, width: 720, height: 480),
      ),
      isNull,
    );
  });
}
