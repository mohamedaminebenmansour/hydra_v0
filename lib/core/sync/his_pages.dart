import '../api/hydra_api.dart';
import '../session/kept_answers.dart';
import 'sync_engine.dart';

/// Reads the pages of a subcontractor and keeps them for the hours without
/// internet.
Future<SyncResult> readHis(HydraApi api, KeptAnswers kept, String token) async {
  const page = HydraPage.his;
  try {
    final answer = await api.fetch(token, page, etag: await kept.etag(page));
    await (answer == null ? kept.seen(page) : kept.keep(page, answer));
    return SyncResult.done;
  } on HydraUnreachable {
    return SyncResult.offline;
  } on HydraRefusal catch (e) {
    // Refused for a reason of the company: what was read stays.
    return e.mustSignIn ? SyncResult.mustSignIn : SyncResult.offline;
  }
}
