import 'package:flutter/widgets.dart';

import 'captured.dart';
import 'shared_sound.dart';

/// Our camera inside the app. There is no way in for a picture of the gallery
/// (rule C1).
abstract interface class CameraPort {
  /// Asks the permission when needed.
  Future<CameraAnswer> open();

  /// What the camera sees. Only after [open] answered [CameraAnswer.ready].
  Widget preview();

  Future<void> setTorch({required bool on});

  /// The path of the picture as the camera made it, still large.
  Future<String> shoot();

  /// The camera is a large user of battery: closed as soon as possible.
  Future<void> close();
}

/// Looks for the image of the office with the camera, to sign in. Keeps no
/// picture.
abstract interface class ScannerPort {
  /// Calls [onFound] with the text of each image seen, until [close].
  Future<CameraAnswer> open(ValueChanged<String> onFound);
  Widget preview();
  Future<void> close();
}

enum CameraAnswer { ready, refused, missing }

abstract interface class VoicePort {
  /// False when the person refused the microphone.
  Future<bool> start(String path);
  Future<void> stop();
}

/// The voice of the office, played on this phone.
abstract interface class SpeakerPort {
  /// Returns at the end of the voice, or when [stop] is called.
  Future<void> play(String path);
  Future<void> stop();
}

abstract interface class LocationPort {
  /// One reading, 10 seconds at most. Null when there is none (rule C2).
  Future<PhonePosition?> read();
}

/// What another app gives with « Partager »: sounds only (rule C1).
abstract interface class SharePort {
  /// Gives each sound one time.
  Future<List<SharedSound>> take();

  /// Something was shared while the app is open.
  void onArrival(void Function() arrived);
}

/// The files of the app: small, named by their id, with their SHA-256.
/// The camera gave a file that is not a whole picture: said on site, at once.
class UnreadablePhoto implements Exception {
  const UnreadablePhoto();
}

abstract interface class FileStore {
  Future<String> newPath(String name);

  /// Reduces the photo, throws the large one away. A picture that no screen
  /// can show is not kept: [UnreadablePhoto] (T396).
  Future<CapturedFile> keepPhoto(String id, String rawPath);

  /// Null when the recording is empty.
  Future<CapturedFile?> keepVoice(String id, String path);

  /// A sound shared by another app, moved here. Null when it is not a sound.
  Future<CapturedFile?> keepShared(String id, String path);

  /// The same file for a correction. Null when it is no longer here.
  Future<CapturedFile?> copy(String id, MediaKind kind, String from);
  Future<void> delete(String path);

  /// A file that the server sent.
  Future<void> write(String path, List<int> bytes);
  Future<bool> has(String path);

  /// True when the phone has no space left for one more photo.
  Future<bool> isFull();

  /// What is on the disk since before [limit].
  Future<List<String>> olderThan(DateTime limit);
}
