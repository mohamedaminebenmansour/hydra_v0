import '../api/hydra_api.dart';
import '../session/kept_answers.dart';
import 'sync_engine.dart';

/// Reads the pages of a subcontractor and keeps them for the hours without
/// internet.
Future<SyncResult> readHis(HydraApi api, KeptAnswers kept, String token) async {
  final first = await _read(api, kept, token, HydraPage.his);
  if (first != SyncResult.done) return first;
  // A server of before has no such page: his contracts stay read.
  final work = await _read(api, kept, token, HydraPage.hisWork);
  return work == SyncResult.mustSignIn ? work : first;
}

Future<SyncResult> _read(
  HydraApi api,
  KeptAnswers kept,
  String token,
  HydraPage page,
) async {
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
