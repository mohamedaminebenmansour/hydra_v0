import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../session/providers.dart';
import '../ui/photos.dart';
import '../ui/pic_choice.dart';
import '../ui/pictures.dart';
import '../ui/tokens.dart';

/// One touch to speak, one to stop: easier than writing with dirty hands.
class VoiceTile extends ConsumerStatefulWidget {
  const VoiceTile({
    required this.recorded,
    required this.onStart,
    required this.onStop,
    required this.onRemove,
    this.onSpeaking,
    this.big = false,
    super.key,
  });

  final bool recorded;

  /// The id of the recording, or null when the microphone is refused.
  final Future<String?> Function() onStart;
  final Future<void> Function(String id) onStop;
  final VoidCallback onRemove;
  final ValueChanged<bool>? onSpeaking;

  /// The first thing of the page: « Dire ».
  final bool big;

  @override
  ConsumerState<VoiceTile> createState() => VoiceTileState();
}

class VoiceTileState extends ConsumerState<VoiceTile> {
  late final AppLifecycleListener _life;
  Timer? _clock;
  String? _id;
  int _seconds = 0;

  /// A call, another app, the app closed while somebody speaks: Android gives
  /// silence to an app that is not seen. What was said is kept.
  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onHide: () => unawaited(stop()));
  }

  @override
  void dispose() {
    _life.dispose();
    _clock?.cancel();
    if (_id case final id?) unawaited(widget.onStop(id));
    super.dispose();
  }

  Future<void> _start() async {
    final id = await widget.onStart();
    if (!mounted) return;
    setState(() {
      _id = id;
      _seconds = 0;
    });
    widget.onSpeaking?.call(id != null);
    if (id == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(L10n.of(context).voiceRefused)));
      return;
    }
    final longest = ref.read(settingProvider).voiceSeconds;
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _seconds++);
      if (_seconds >= longest) unawaited(stop());
    });
  }

  /// Also called by « Envoyer » while the person still speaks.
  Future<void> stop() async {
    _clock?.cancel();
    final id = _id;
    if (id == null) return;
    setState(() => _id = null);
    await widget.onStop(id);
    if (mounted) widget.onSpeaking?.call(false);
  }

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final recording = _id != null;
    final tile = PicTile(
      pic: recording ? Pic.stop : Pic.mic,
      picColor: widget.recorded && !recording ? Hy.ok : Hy.bad,
      label: recording
          ? words.voiceStop(_seconds)
          : widget.recorded
          ? words.voiceAdded
          : widget.big
          ? words.sayPress
          : words.voiceAdd,
      chosen: recording || widget.recorded,
      tone: recording ? Hy.bad : Hy.ok,
      size: widget.big ? Hy.picture : Hy.bigIcon,
      soft: recording ? Hy.badSoft : Hy.okSoft,
      onTap: recording
          ? stop
          : widget.recorded
          ? null
          : _start,
    );
    if (!widget.recorded || recording) return tile;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        tile,
        RemoveButton(label: words.voiceRemove, onPressed: widget.onRemove),
      ],
    );
  }
}
