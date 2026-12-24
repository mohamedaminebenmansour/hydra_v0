import 'package:record/record.dart';

import 'ports.dart';

/// A voice, not music: one channel, 16 kHz, about 240 KB a minute.
class PhoneVoice implements VoicePort {
  final _recorder = AudioRecorder();

  @override
  Future<bool> start(String path) async {
    if (!await _recorder.hasPermission()) return false;
    await _recorder.start(
      const RecordConfig(bitRate: 32000, sampleRate: 16000, numChannels: 1),
      path: path,
    );
    return true;
  }

  @override
  Future<void> stop() => _recorder.stop();
}
