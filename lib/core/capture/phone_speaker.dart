import 'package:just_audio/just_audio.dart';

import 'ports.dart';

/// Plays AAC and Opus, what the browsers of the office record.
class PhoneSpeaker implements SpeakerPort {
  AudioPlayer? _player;

  @override
  Future<void> play(String path) async {
    await stop();
    final player = _player = AudioPlayer();
    await player.setFilePath(path);
    await player.play();
    await stop();
  }

  @override
  Future<void> stop() async {
    final player = _player;
    _player = null;
    await player?.dispose();
  }
}
