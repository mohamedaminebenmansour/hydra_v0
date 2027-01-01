import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';

import 'one_ask.dart';
import 'ports.dart';

/// The camera behind the phone, without sound. Asks the permission when needed.
Future<(CameraAnswer, CameraController?)> openBackCamera(
  ResolutionPreset size,
  ImageFormatGroup format,
) async {
  CameraController? controller;
  try {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return (CameraAnswer.missing, null);
    final back = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );
    controller = CameraController(
      back,
      size,
      enableAudio: false,
      imageFormatGroup: format,
    );
    await OneAsk.phone.turn(controller.initialize);
    return (CameraAnswer.ready, controller);
  } on CameraException catch (e) {
    await controller?.dispose();
    return (
      e.code.contains('AccessDenied')
          ? CameraAnswer.refused
          : CameraAnswer.missing,
      null,
    );
  }
}

class PhoneCamera implements CameraPort {
  CameraController? _controller;

  @override
  Future<CameraAnswer> open() async {
    await close();
    final (answer, controller) = await openBackCamera(
      ResolutionPreset.veryHigh,
      ImageFormatGroup.jpeg,
    );
    _controller = controller;
    return answer;
  }

  @override
  Widget preview() => CameraPreview(_controller!);

  @override
  Future<void> setTorch({required bool on}) async =>
      _controller?.setFlashMode(on ? FlashMode.torch : FlashMode.off);

  @override
  Future<String> shoot() async => (await _controller!.takePicture()).path;

  @override
  Future<void> close() async {
    final controller = _controller;
    _controller = null;
    await controller?.dispose();
  }
}
