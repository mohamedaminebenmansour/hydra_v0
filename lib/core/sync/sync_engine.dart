import 'dart:convert';
import 'dart:io';

import '../api/hydra_api.dart';
import '../api/models/entry_answers.dart';
import '../db/app_database.dart';
import '../entries/entry_draft.dart';
import '../session/kept_answers.dart';
import 'network_port.dart';
import 'office_voices.dart';
import 'outbox.dart';

enum SyncResult { done, offline, mustSignIn }

/// Sends what waits, then reads what changed (SYNC.md §4). The only part of
/// the app that talks to the server, beside sign-in.
class SyncEngine {
  SyncEngine({
    required this.api,
    required this.outbox,
    required this.kept,
    required this.voices,
    required this.network,
    required this.token,
    required this.now,
    required this.photosOnWifi,
  });

  final HydraApi api;
  final Outbox outbox;
  final KeptAnswers kept;
  final OfficeVoices voices;
  final NetworkPort network;
  final String token;
  final DateTime Function() now;
  final bool photosOnWifi;

  /// [byPerson]: « Envoyer » was pressed, so nothing waits for its turn, and
  /// photos leave even without Wi-Fi.
  Future<SyncResult> run({bool byPerson = false}) async {
    final link = await network.now();
    if (link == Network.none) return SyncResult.offline;
    try {
      await _sendEntries(all: byPerson);
      await _sendFiles(
        all: byPerson,
        photos: byPerson || !photosOnWifi || link == Network.wifi,
      );
      await _read(HydraPage.start);
      if (await _read(HydraPage.mine) case final body?) {
        await outbox.applyMine(body);
      }
      await _readMoney();
      await voices.bring(await outbox.spokenRefusals());
      return SyncResult.done;
    } on HydraUnreachable {
      return SyncResult.offline;
    } on HydraRefusal catch (e) {
      if (e.mustSignIn) return SyncResult.mustSignIn;
      rethrow;
    }
  }

  Future<void> _sendEntries({required bool all}) async {
    while (true) {
      final rows = await outbox.dueEntries(all: all);
      if (rows.isEmpty) return;
      final answers = await _ask(rows);
      for (final row in rows) {
        await outbox.entryAnswered(row, answers[row.id]);
      }
      // An entry that must wait would come back at once with « all ».
      if (rows.length < Outbox.entriesAtOnce) return;
      if (!rows.any((r) => answers[r.id]?.received ?? false)) return;
    }
  }

  Future<Map<String?, EntryResult>> _ask(List<EntryRow> rows) async {
    try {
      final answers = await api.sendEntries(token, [
        for (final row in rows) _toServer(row),
      ], sentAt: now());
      return {for (final a in answers) a.id: a};
    } on Exception catch (e) {
      final signIn = e is HydraRefusal && e.mustSignIn;
      for (final row in rows) {
        if (!signIn) await outbox.entryFailed(row);
      }
      rethrow;
    }
  }

  static Map<String, dynamic> _toServer(EntryRow row) =>
      (jsonDecode(row.body) as Map<String, dynamic>)
        ..removeWhere((key, _) => EntryDraft.ownKeys.contains(key));

  Future<void> _sendFiles({required bool all, required bool photos}) async {
    for (final row in await outbox.dueFiles(all: all, photos: photos)) {
      try {
        await api.sendFile(token, toOutgoing(row));
        await outbox.fileReceived(row.id);
      } on HydraUnreachable {
        await outbox.fileFailed(row, counts: false);
        rethrow;
      } on HydraRefusal catch (e) {
        if (e.mustSignIn) rethrow;
        await outbox.fileFailed(row, counts: true);
      } on FileSystemException {
        await outbox.fileStuck(row.id);
      }
    }
  }

  /// A server from before « Mon argent » answers 404: the rest still works.
  Future<void> _readMoney() async {
    try {
      await _read(HydraPage.money);
    } on HydraRefusal catch (e) {
      if (e.mustSignIn) rethrow;
    }
  }

  /// The new body, or null when nothing changed.
  Future<String?> _read(HydraPage page) async {
    final answer = await api.fetch(token, page, etag: await kept.etag(page));
    if (answer == null) {
      await kept.seen(page);
      return null;
    }
    await kept.keep(page, answer);
    return answer.body;
  }
}
