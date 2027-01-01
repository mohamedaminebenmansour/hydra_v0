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
    this.before,
    super.key,
  });

  final String hint;
  final EntryForm form;

  /// The path of the large picture. [more]: another photo follows, the camera
  /// stays open (T373).
  final Future<void> Function(String path, {required bool more}) onTaken;
  final VoidCallback onLeave;

  /// In a corner of the camera: what was here the last time.
  final Widget? before;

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

  /// The last photo could not be read: it was not kept.
  bool _bad = false;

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

  Future<void> _shoot({bool more = false}) async {
    if (_taking || _asleep) return;
    setState(() => _taking = true);
    unawaited(HapticFeedback.mediumImpact());
    try {
      final path = await _camera.shoot();
      _sleep?.cancel();
      await widget.onTaken(path, more: more);
      if (mounted) setState(() => _bad = false);
      if (more && mounted) _sleep = Timer(_awake, _close);
    } on UnreadablePhoto {
      // The camera stays open: the button takes it again.
      if (mounted) {
        setState(() => _bad = true);
        _sleep = Timer(_awake, _close);
      }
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
    final taken = widget.form.draft.photos.length;
    // The last photo of an entry is taken by the large button.
    final more = taken + 1 < EntryFormNotifier.mostPhotos;
    return Scaffold(
      backgroundColor: Hy.camera,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(form: widget.form, onLeave: widget.onLeave),
            Expanded(child: _corner(Center(child: _view(words, ready)), ready)),
            Padding(
              padding: const EdgeInsets.all(Hy.s3),
              child: _bad
                  ? _Bad(text: words.photoBad)
                  : Text(
                      taken == 0 ? widget.hint : words.photosTaken(taken),
                      style: _onDark,
                    ),
            ),
            _BottomBar(
              torch: _torch,
              onLight: ready ? _light : null,
              onShoot: ready && !_taking ? _shoot : null,
              onMore: ready && !_taking && more
                  ? () => _shoot(more: true)
                  : null,
            ),
            TextButton(
              onPressed: widget.onLeave,
              child: Text(
                taken == 0 ? words.withoutPhoto : words.goOn,
                style: _onDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _corner(Widget view, bool ready) => Stack(
    fit: StackFit.expand,
    children: [
      view,
      if (ready && widget.before != null)
        PositionedDirectional(top: 0, start: Hy.s4, child: widget.before!),
    ],
  );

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

class _Bad extends StatelessWidget {
  const _Bad({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Row(
      spacing: Hy.s2,
      children: [
        const Icon(Icons.error_outline, size: Hy.icon, color: Hy.onBrand),
        Expanded(
          child: Text(
            text,
            style: _onDark.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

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
    required this.onMore,
  });

  final bool torch;
  final VoidCallback? onLight;
  final VoidCallback? onShoot;

  /// One photo, and another after it.
  final VoidCallback? onMore;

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
        _more(words),
      ],
    );
  }

  Widget _more(L10n words) {
    final color = onMore == null ? Hy.ink2 : Hy.onBrand;
    return InkResponse(
      key: const Key('more'),
      onTap: onMore,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: Hy.touch,
          minHeight: Hy.touch,
          maxWidth: Hy.square,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo_outlined, size: Hy.icon, color: color),
            Text(
              words.onePhotoMore,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: Hy.textSmall, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
