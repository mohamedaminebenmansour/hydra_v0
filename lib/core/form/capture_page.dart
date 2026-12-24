import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../capture/ports.dart';
import '../capture/providers.dart';
import '../l10n/app_localizations.dart';
import '../ui/tokens.dart';
import 'entry_form.dart';

/// The camera is the form (DESIGN.md §1): it opens at once, full screen.
class CapturePage extends ConsumerStatefulWidget {
  const CapturePage({
    required this.hint,
    required this.form,
    required this.onTaken,
    required this.onLeave,
    super.key,
  });

  final String hint;
  final EntryForm form;

  /// The path of the large picture.
  final Future<void> Function(String path) onTaken;
  final VoidCallback onLeave;

  @override
  ConsumerState<CapturePage> createState() => _CapturePageState();
}

class _CapturePageState extends ConsumerState<CapturePage> {
  /// Without a touch, the camera closes: it empties the battery.
  static const _awake = Duration(seconds: 60);

  late final CameraPort _camera = ref.read(cameraProvider);
  late final AppLifecycleListener _life;
  Timer? _sleep;
  CameraAnswer? _answer;
  bool _asleep = false;
  bool _torch = false;
  bool _taking = false;
  bool _full = false;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onHide: _close, onShow: _open);
    unawaited(_open());
  }

  @override
  void dispose() {
    _life.dispose();
    _sleep?.cancel();
    unawaited(_camera.close());
    super.dispose();
  }

  Future<void> _open() async {
    final answer = await _camera.open();
    if (!mounted) return _camera.close();
    setState(() {
      _answer = answer;
      _asleep = false;
      _torch = false;
      _full = false;
    });
    _sleep?.cancel();
    if (answer == CameraAnswer.ready) _sleep = Timer(_awake, _close);
  }

  void _close() {
    if (!mounted || _answer != CameraAnswer.ready) return;
    setState(() => _asleep = true);
    unawaited(_camera.close());
  }

  Future<void> _shoot() async {
    if (_taking || _asleep) return;
    setState(() => _taking = true);
    unawaited(HapticFeedback.mediumImpact());
    try {
      final path = await _camera.shoot();
      _sleep?.cancel();
      await widget.onTaken(path);
    } on Exception {
      final full = await ref.read(fileStoreProvider).isFull();
      if (mounted) {
        setState(() {
          _full = full;
          _answer = CameraAnswer.missing;
        });
      }
    } finally {
      if (mounted) setState(() => _taking = false);
    }
  }

  Future<void> _light() async {
    setState(() => _torch = !_torch);
    await _camera.setTorch(on: _torch);
  }

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final ready = _answer == CameraAnswer.ready && !_asleep;
    return Scaffold(
      backgroundColor: Hy.camera,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(form: widget.form, onLeave: widget.onLeave),
            Expanded(child: Center(child: _view(words, ready))),
            Padding(
              padding: const EdgeInsets.all(Hy.s3),
              child: Text(widget.hint, style: _onDark),
            ),
            _BottomBar(
              torch: _torch,
              onLight: ready ? _light : null,
              onShoot: ready && !_taking ? _shoot : null,
            ),
            TextButton(
              onPressed: widget.onLeave,
              child: Text(words.withoutPhoto, style: _onDark),
            ),
          ],
        ),
      ),
    );
  }

  Widget _view(L10n words, bool ready) {
    if (_asleep) {
      return _Message(text: words.cameraSleeping, onTap: _open);
    }
    return switch (_answer) {
      null => const CircularProgressIndicator(color: Hy.onBrand),
      CameraAnswer.ready => _camera.preview(),
      CameraAnswer.refused => _Message(text: words.cameraRefused, onTap: _open),
      CameraAnswer.missing => _Message(
        text: _full ? words.phoneFull : words.cameraMissing,
        onTap: _open,
      ),
    };
  }
}

const _onDark = TextStyle(fontSize: Hy.text, color: Hy.onBrand);

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.all(Hy.s5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: Hy.s3,
        children: [
          const Icon(
            Icons.photo_camera_outlined,
            size: Hy.bigIcon,
            color: Hy.onBrand,
          ),
          Text(text, textAlign: TextAlign.center, style: _onDark),
        ],
      ),
    ),
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.form, required this.onLeave});

  final EntryForm form;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final position = form.draft.position;
    return Row(
      children: [
        IconButton(
          onPressed: onLeave,
          tooltip: words.back,
          iconSize: Hy.icon,
          constraints: const BoxConstraints.tightFor(
            width: Hy.touch,
            height: Hy.touch,
          ),
          icon: const Icon(Icons.close, color: Hy.onBrand),
        ),
        Expanded(
          child: Text(
            position != null
                ? words.positionFound(position.accuracyM.round())
                : form.position == PositionSearch.done
                ? words.positionNone
                : words.positionSearch,
            textAlign: TextAlign.end,
            style: _onDark,
          ),
        ),
        const SizedBox(width: Hy.s1),
        const Icon(Icons.place_outlined, color: Hy.onBrand),
        const SizedBox(width: Hy.s4),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.torch,
    required this.onLight,
    required this.onShoot,
  });

  final bool torch;
  final VoidCallback? onLight;
  final VoidCallback? onShoot;

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          onPressed: onLight,
          tooltip: words.light,
          iconSize: Hy.icon,
          constraints: const BoxConstraints.tightFor(
            width: Hy.touch,
            height: Hy.touch,
          ),
          icon: Icon(
            torch ? Icons.flash_on : Icons.flash_off,
            color: Hy.onBrand,
          ),
        ),
        Semantics(
          button: true,
          label: words.takePhoto,
          child: InkResponse(
            key: const Key('shutter'),
            onTap: onShoot,
            radius: Hy.shutter / 2,
            child: Container(
              width: Hy.shutter,
              height: Hy.shutter,
              padding: const EdgeInsets.all(Hy.s2),
              decoration: ShapeDecoration(
                shape: CircleBorder(
                  side: BorderSide(
                    width: Hy.s1,
                    color: onShoot == null ? Hy.ink2 : Hy.onBrand,
                  ),
                ),
              ),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: const CircleBorder(),
                  color: onShoot == null ? Hy.ink2 : Hy.onBrand,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: Hy.touch),
      ],
    );
  }
}
