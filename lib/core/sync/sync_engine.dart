import 'dart:convert';
import 'dart:io';

import '../api/hydra_api.dart';
import '../api/models/entry_answers.dart';
import '../api/models/places_answer.dart';
import '../capture/captured.dart';
import '../db/app_database.dart';
import '../entries/entry_draft.dart';
import '../session/heard_voices.dart';
import '../session/kept_answers.dart';
import 'network_port.dart';
import 'office_news.dart';
import 'office_voices.dart';
import 'outbox.dart';
import 'phone_state.dart';

enum SyncResult { done, offline, mustSignIn }

/// Sends what waits, then reads what changed (SYNC.md §4). The only part of
/// the app that talks to the server, beside sign-in.
class SyncEngine {
  SyncEngine({
    required this.api,
    required this.outbox,
    required this.kept,
    required this.voices,
    required this.heard,
    required this.network,
    required this.state,
    required this.token,
    required this.now,
    required this.photosOnWifi,
    this.his = false,
  });

  final HydraApi api;
  final Outbox outbox;
  final KeptAnswers kept;
  final OfficeVoices voices;
  final HeardVoices heard;
  final NetworkPort network;
  final PhoneStateTeller state;
  final String token;
  final DateTime Function() now;
  final bool photosOnWifi;

  /// The phone of a subcontractor: his addresses and nothing of the company.
  final bool his;

  /// What the office did since the last time.
  final news = <OfficeNews>[];

  /// After so many failures in a row, it is the server and not one photo.
  static const _failuresInARow = 3;

  /// [byPerson]: « Envoyer » was pressed, so nothing waits for its turn, and
  /// photos leave even without Wi-Fi.
  ///
  /// The answers of the office are light: they come before the photos.
  Future<SyncResult> run({bool byPerson = false}) async {
    final link = await network.now();
    if (link == Network.none) return SyncResult.offline;
    try {
      await _sendEntries(all: byPerson);
      if (his) return await _readHis();
      await _sayHeard();
      final problem = await _readAnswers();
      if (problem != null && problem.nothingRead) return SyncResult.offline;
      await _sendFiles(
        all: byPerson,
        photos: byPerson || !photosOnWifi || link == Network.wifi,
      );
      await state.alone(token);
      return switch (problem?.cause) {
        null => SyncResult.done,
        HydraUnreachable() => SyncResult.offline,
        final refusal => throw refusal,
      };
    } on HydraUnreachable {
      await state.failed(FailureWhat.entry, FailureWhy.network);
      return SyncResult.offline;
    } on HydraRefusal catch (e) {
      if (e.mustSignIn) return SyncResult.mustSignIn;
      rethrow;
    }
  }

  /// His contracts, his work, and what became of what he proposed.
  Future<SyncResult> _readHis() async {
    try {
      await _read(HydraPage.his);
      await _readNew(HydraPage.hisWork);
      if (await _readNew(HydraPage.hisMine) case final body?) {
        await outbox.applyMine(body);
      }
      return SyncResult.done;
    } on HydraRefusal catch (e) {
      // Refused for a reason of the company: what was read stays.
      return e.mustSignIn ? SyncResult.mustSignIn : SyncResult.offline;
    }
  }

  Future<void> _sendEntries({required bool all}) async {
    while (true) {
      final rows = await outbox.dueEntries(all: all);
      if (rows.isEmpty) return;
      final received = await _sendTogether(rows);
      // An entry that must wait would come back at once with « all ».
      if (rows.length < Outbox.entriesAtOnce || received == 0) return;
    }
  }

  /// How many the server has. When it falls on the group, each entry goes
  /// alone: the one that makes it fall must not hold the others.
  Future<int> _sendTogether(List<EntryRow> rows) async {
    try {
      return await _ask(rows);
    } on HydraFailed {
      await state.failed(FailureWhat.entry, FailureWhy.server);
      if (rows.length == 1) return 0;
    }
    var received = 0;
    var failures = 0;
    for (final row in rows) {
      try {
        received += await _ask([row]);
        failures = 0;
      } on HydraFailed {
        if (++failures == _failuresInARow) break;
      }
    }
    return received;
  }

  Future<int> _ask(List<EntryRow> rows) async {
    final Map<String?, EntryResult> answers;
    try {
      answers = {
        for (final a in await api.sendEntries(
          token,
          [for (final row in rows) _toServer(row)],
          sentAt: now(),
          his: his,
        ))
          a.id: a,
      };
    } on Exception catch (e) {
      final signIn = e is HydraRefusal && e.mustSignIn;
      for (final row in rows) {
        if (!signIn) await outbox.entryFailed(row);
      }
      rethrow;
    }
    for (final row in rows) {
      final answer = answers[row.id];
      await outbox.entryAnswered(row, answer);
      if (answer?.rejected ?? false) {
        await state.failed(FailureWhat.entry, FailureWhy.refused);
      }
    }
    return rows.where((r) => answers[r.id]?.received ?? false).length;
  }

  static Map<String, dynamic> _toServer(EntryRow row) =>
      (jsonDecode(row.body) as Map<String, dynamic>)
        ..removeWhere((key, _) => EntryDraft.ownKeys.contains(key));

  Future<void> _sendFiles({required bool all, required bool photos}) async {
    final failed = <MediaRow>[];
    var failures = 0;
    var received = 0;
    for (final row in await outbox.dueFiles(all: all, photos: photos)) {
      try {
        await api.sendFile(token, toOutgoing(row));
        await outbox.fileReceived(row.id);
        received++;
        failures = 0;
      } on HydraUnreachable catch (e) {
        await outbox.fileFailed(row, counts: false);
        if (e is! HydraFailed) rethrow;
        await state.failed(_what(row), FailureWhy.server);
        failed.add(row);
        if (++failures == _failuresInARow) break;
      } on HydraRefusal catch (e) {
        if (e.mustSignIn) rethrow;
        await state.failed(_what(row), FailureWhy.refused);
        await outbox.fileFailed(row, counts: true);
      } on FileSystemException {
        await state.failed(_what(row), FailureWhy.gone);
        await outbox.fileStuck(row.id);
      }
    }
    // Another file passed: the server works, so the fault is in this one.
    if (received == 0) return;
    for (final row in failed) {
      await outbox.fileFailed(row, counts: true);
    }
  }

  static FailureWhat _what(MediaRow row) =>
      row.kind == MediaKind.voice.name ? FailureWhat.voice : FailureWhat.photo;

  /// One page that fails does not stop the others, nor the photos after them.
  /// Null when all went well.
  Future<_Problem?> _readAnswers() async {
    Exception? cause;
    var read = 0;
    final steps = [
      () => _read(HydraPage.start),
      _readMine,
      () => _readNew(HydraPage.money),
      _readPlaces,
    ];
    for (final step in steps) {
      try {
        await step();
        read++;
      } on HydraFailed catch (e) {
        cause ??= e;
      } on HydraRefusal catch (e) {
        if (e.mustSignIn) rethrow;
        read++;
        cause ??= e;
      }
    }
    try {
      await voices.bring(await outbox.officeVoices());
    } on HydraFailed catch (e) {
      cause ??= e;
    }
    return cause == null ? null : _Problem(cause, nothingRead: read == 0);
  }

  Future<void> _readMine() async {
    if (await _read(HydraPage.mine) case final body?) {
      news.addAll(await outbox.applyMine(body));
    }
  }

  /// A server from before this page answers 404: the rest still works.
  Future<String?> _readNew(HydraPage page) async {
    try {
      return await _read(page);
    } on HydraRefusal catch (e) {
      if (e.mustSignIn) rethrow;
      return null;
    }
  }

  /// The voices left on the map come at once: they are played without internet.
  Future<void> _readPlaces() async {
    final body = await _readNew(HydraPage.places);
    if (body != null) {
      final all = PlacesAnswer.fromJson(
        jsonDecode(body) as Map<String, dynamic>,
      ).messages;
      await heard.keepOnly({for (final m in all) m.id});
    }
    await voices.bring(await _unheard());
  }

  Future<List<String>> _unheard() async {
    final places = await kept.places();
    final here = await heard.read();
    return [
      for (final m in places?.messages ?? const <LeftMessage>[])
        if (m.forMe && m.voice && !m.heard && !here.played.contains(m.id)) m.id,
    ];
  }

  /// A message that is gone, or a server of before: there is nobody to tell.
  Future<void> _sayHeard() async {
    for (final id in (await heard.read()).toSay) {
      try {
        await api.sayHeard(token, id);
      } on HydraFailed {
        continue;
      } on HydraRefusal catch (e) {
        if (e.mustSignIn) rethrow;
      }
      await heard.said(id);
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

class _Problem {
  const _Problem(this.cause, {required this.nothingRead});
  final Exception cause;

  /// The server falls on everything: no photo is worth sending now.
  final bool nothingRead;
}
