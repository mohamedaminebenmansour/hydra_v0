import '../api/hydra_api.dart';
import '../capture/ports.dart';
import '../entries/office_answer.dart';

/// The voices of the office, kept a week on the phone: a refusal is often read
/// where there is no internet.
class OfficeVoices {
  const OfficeVoices(this._api, this._files, this._token);

  final HydraApi _api;
  final FileStore _files;
  final String _token;

  /// The file of this voice, asked from the server when it is not here.
  Future<String> path(String entryId) async {
    final path = await _files.newPath(OfficeAnswer.fileName(entryId));
    if (!await _files.has(path)) {
      await _files.write(path, await _api.officeVoice(_token, entryId));
    }
    return path;
  }

  /// A voice that the server no longer has stops nothing else.
  Future<void> bring(List<String> entryIds) async {
    for (final id in entryIds) {
      try {
        await path(id);
      } on HydraRefusal catch (e) {
        if (e.mustSignIn) rethrow;
      }
    }
  }
}
