import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../capture/ports.dart';
import '../capture/providers.dart';
import '../l10n/app_localizations.dart';
import '../ui/pic_choice.dart';
import '../ui/pictures.dart';
import '../ui/tokens.dart';

/// A sound to hear: one touch to listen, one to stop.
class VoicePlay extends ConsumerStatefulWidget {
  const VoicePlay({required this.label, required this.path, super.key});

  final String label;

  /// Null: it is not on this phone and there is no internet.
  final Future<String?> Function() path;

  @override
  ConsumerState<VoicePlay> createState() => _VoicePlayState();
}

class _VoicePlayState extends ConsumerState<VoicePlay> {
  // Kept: the page may close while the voice plays.
  late final SpeakerPort _speaker = ref.read(speakerProvider);
  bool _plays = false;

  @override
  void dispose() {
    if (_plays) unawaited(_speaker.stop());
    super.dispose();
  }

  Future<void> _listen() async {
    if (_plays) return _speaker.stop();
    final words = L10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _plays = true);
    final path = await widget.path();
    if (path == null) {
      messenger.showSnackBar(SnackBar(content: Text(words.officeVoiceLater)));
    } else if (mounted) {
      await _speaker.play(path);
    }
    if (mounted) setState(() => _plays = false);
  }

  @override
  Widget build(BuildContext context) => PicTile(
    pic: _plays ? Pic.stop : Pic.listen,
    picColor: _plays ? Hy.bad : Hy.brand,
    label: _plays ? L10n.of(context).officeVoiceStop : widget.label,
    onTap: _listen,
  );
}
