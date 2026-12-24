import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';

import 'ports.dart';

class PhoneCamera implements CameraPort {
  CameraController? _controller;

  @override
  Future<CameraAnswer> open() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return CameraAnswer.missing;
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      await close();
      final controller = CameraController(
        back,
        ResolutionPreset.veryHigh,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      _controller = controller;
      await controller.initialize();
      return CameraAnswer.ready;
    } on CameraException catch (e) {
      await close();
      return e.code.contains('AccessDenied')
          ? CameraAnswer.refused
          : CameraAnswer.missing;
    }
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
