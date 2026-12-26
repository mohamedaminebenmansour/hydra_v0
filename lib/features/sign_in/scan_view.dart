import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/capture/ports.dart';
import '../../core/capture/providers.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/ui/tokens.dart';

/// The camera looks for the image of the office. Nothing to press.
class ScanView extends ConsumerStatefulWidget {
  const ScanView({required this.onFound, required this.onAsleep, super.key});

  final ValueChanged<String> onFound;

  /// Nothing seen for a long time: the camera empties the battery.
  final VoidCallback onAsleep;

  @override
  ConsumerState<ScanView> createState() => _ScanViewState();
}

class _ScanViewState extends ConsumerState<ScanView> {
  static const _awake = Duration(seconds: 60);

  late final ScannerPort _scanner = ref.read(scannerProvider);
  late final AppLifecycleListener _life;
  late final Timer _sleep;
  CameraAnswer? _answer;
  bool _found = false;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onHide: _close, onShow: _open);
    _sleep = Timer(_awake, widget.onAsleep);
    unawaited(_open());
  }

  @override
  void dispose() {
    _life.dispose();
    _sleep.cancel();
    unawaited(_scanner.close());
    super.dispose();
  }

  Future<void> _open() async {
    final answer = await _scanner.open(_see);
    if (!mounted) return _scanner.close();
    setState(() => _answer = answer);
  }

  void _close() {
    if (mounted) setState(() => _answer = null);
    unawaited(_scanner.close());
  }

  void _see(String text) {
    // Another image of the street is not a code of HYDRA.
    if (_found || !mounted || !text.startsWith('HYDRA-')) return;
    _found = true;
    unawaited(HapticFeedback.mediumImpact());
    widget.onFound(text);
  }

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(Hy.radius),
      child: ColoredBox(
        color: Hy.camera,
        child: AspectRatio(
          aspectRatio: 1,
          child: switch (_answer) {
            null => const Center(
              child: CircularProgressIndicator(color: Hy.onBrand),
            ),
            CameraAnswer.ready => FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: MediaQuery.sizeOf(context).width,
                child: _scanner.preview(),
              ),
            ),
            CameraAnswer.refused || CameraAnswer.missing => Center(
              child: Padding(
                padding: const EdgeInsets.all(Hy.s5),
                child: Text(
                  words.scanNoCamera,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: Hy.text, color: Hy.onBrand),
                ),
              ),
            ),
          },
        ),
      ),
    );
  }
}
