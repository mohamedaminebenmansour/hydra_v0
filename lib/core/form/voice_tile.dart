import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../session/providers.dart';
import '../ui/cards.dart';
import '../ui/tokens.dart';

/// One touch to speak, one to stop: easier than writing with dirty hands.
class VoiceTile extends ConsumerStatefulWidget {
  const VoiceTile({
    required this.recorded,
    required this.onStart,
    required this.onStop,
    required this.onRemove,
    super.key,
  });

  final bool recorded;

  /// The id of the recording, or null when the microphone is refused.
  final Future<String?> Function() onStart;
  final Future<void> Function(String id) onStop;
  final VoidCallback onRemove;

  @override
  ConsumerState<VoiceTile> createState() => VoiceTileState();
}

class VoiceTileState extends ConsumerState<VoiceTile> {
  Timer? _clock;
  String? _id;
  int _seconds = 0;
  bool _refused = false;

  @override
  void dispose() {
    _clock?.cancel();
    if (_id case final id?) unawaited(widget.onStop(id));
    super.dispose();
  }

  Future<void> _start() async {
    final id = await widget.onStart();
    if (!mounted) return;
    setState(() {
      _id = id;
      _refused = id == null;
      _seconds = 0;
    });
    if (id == null) return;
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
  }

  @override
  Widget build(BuildContext context) {
    final words = L10n.of(context);
    final recording = _id != null;
    return HyCard(
      lineColor: recording ? Hy.bad : Hy.line,
      onTap: recording
          ? stop
          : widget.recorded
          ? null
          : _start,
      child: Row(
        spacing: Hy.s3,
        children: [
          Icon(
            recording
                ? Icons.stop_circle
                : widget.recorded
                ? Icons.check_circle
                : Icons.mic_none,
            size: Hy.icon,
            color: recording
                ? Hy.bad
                : widget.recorded
                ? Hy.ok
                : Hy.ink,
          ),
          Expanded(
            child: Text(
              recording
                  ? words.voiceStop(_seconds)
                  : widget.recorded
                  ? words.voiceAdded
                  : _refused
                  ? words.voiceRefused
                  : words.voiceAdd,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (widget.recorded && !recording)
            IconButton(
              onPressed: widget.onRemove,
              tooltip: words.voiceRemove,
              icon: const Icon(Icons.delete_outline, color: Hy.ink2),
            ),
        ],
      ),
    );
  }
}
