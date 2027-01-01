import 'dart:convert';

import 'package:drift/drift.dart';

import '../api/hydra_api.dart';
import '../api/models/entry_answers.dart';
import '../capture/captured.dart';
import '../db/app_database.dart';
import '../entries/entry_draft.dart';
import '../entries/entry_repository.dart';
import '../entries/entry_state.dart';
import '../entries/office_answer.dart';
import 'cleaning.dart';
import 'backoff.dart';
import 'office_news.dart';

/// What waits to leave, and what the server answered: only the database.
class Outbox {
  Outbox(this._db, this._now, this.ownerId);

  final AppDatabase _db;
  final DateTime Function() _now;
  final String ownerId;

  static const entriesAtOnce = 50;
  static const _triesOfAFile = 5;

  /// [all] forgets the waiting time: the person pressed « Envoyer ».
  Future<List<EntryRow>> dueEntries({required bool all}) =>
      (_db.select(_db.entryRows)
            ..where(
              (e) =>
                  e.ownerId.equals(ownerId) &
                  e.state.equals(EntryState.saved.name) &
                  _due(e.nextTryAt, e.tries, all: all),
            )
            ..orderBy([(e) => OrderingTerm.asc(e.capturedAt)])
            ..limit(entriesAtOnce))
          .get();

  /// Voices first: they are light and often say the most. A file leaves only
  /// when the server already has its entry.
  Future<List<MediaRow>> dueFiles({
    required bool all,
    required bool photos,
  }) async {
    final query =
        _db.select(_db.mediaRows).join([
            innerJoin(
              _db.entryRows,
              _db.entryRows.id.equalsExp(_db.mediaRows.entryId),
              useColumns: false,
            ),
          ])
          ..where(
            _db.entryRows.ownerId.equals(ownerId) &
                _db.entryRows.state.isNotIn([
                  EntryState.saved.name,
                  EntryState.stopped.name,
                ]) &
                _db.mediaRows.state.equals(MediaState.waiting.name) &
                _due(_db.mediaRows.nextTryAt, _db.mediaRows.tries, all: all),
          )
          ..orderBy([
            OrderingTerm.desc(_db.mediaRows.kind),
            // A file that failed takes its turn again after the others.
            OrderingTerm.asc(_db.mediaRows.nextTryAt),
            OrderingTerm.asc(_db.mediaRows.createdAt),
          ]);
    if (!photos) {
      query.where(_db.mediaRows.kind.equals(MediaKind.voice.name));
    }
    return [for (final r in await query.get()) r.readTable(_db.mediaRows)];
  }

  /// The five seconds of « Annuler » are never shortened.
  Expression<bool> _due(
    DateTimeColumn at,
    IntColumn tries, {
    required bool all,
  }) {
    final now = at.isSmallerOrEqualValue(_now());
    return all ? now | tries.isBiggerThanValue(0) : now;
  }

  Future<void> entryAnswered(EntryRow row, EntryResult? answer) {
    if (answer?.received ?? false) {
      return _setEntry(
        row.id,
        // The office gives no answer to an answer, nor to a day closed.
        EntryRowsCompanion(
          state: Value(
            EntryKind.ofWord(row.kind)?.isEnd ?? false
                ? EntryState.accepted.name
                : EntryState.sent.name,
          ),
        ),
      );
    }
    if (answer?.rejected ?? false) {
      return _setEntry(
        row.id,
        EntryRowsCompanion(
          state: Value(EntryState.stopped.name),
          reason: Value(answer!.message),
        ),
      );
    }
    return entryFailed(row);
  }

  Future<void> entryFailed(EntryRow row) => _setEntry(
    row.id,
    EntryRowsCompanion(
      tries: Value(row.tries + 1),
      nextTryAt: Value(_now().add(waitAfter(row.tries + 1))),
    ),
  );

  Future<void> _setEntry(String id, EntryRowsCompanion values) =>
      (_db.update(_db.entryRows)..where((e) => e.id.equals(id))).write(values);

  Future<void> fileReceived(String id) =>
      _setFile(id, MediaRowsCompanion(state: Value(MediaState.received.name)));

  /// The server refused this file, or it is no longer on the phone.
  Future<void> fileStuck(String id) =>
      _setFile(id, MediaRowsCompanion(state: Value(MediaState.stuck.name)));

  /// No network is nobody's fault: it does not count as one of the five.
  Future<void> fileFailed(MediaRow row, {required bool counts}) {
    final tries = row.tries + 1;
    if (counts && tries >= _triesOfAFile) return fileStuck(row.id);
    return _setFile(
      row.id,
      MediaRowsCompanion(
        tries: counts ? Value(tries) : const Value.absent(),
        nextTryAt: Value(_now().add(waitAfter(tries))),
      ),
    );
  }

  Future<void> _setFile(String id, MediaRowsCompanion values) =>
      (_db.update(_db.mediaRows)..where((m) => m.id.equals(id))).write(values);

  /// « Réessayer » on an entry « À revoir ».
  Future<void> retryFiles(String entryId) =>
      (_db.update(_db.mediaRows)..where(
            (m) =>
                m.entryId.equals(entryId) &
                m.state.equals(MediaState.stuck.name),
          ))
          .write(
            MediaRowsCompanion(
              state: Value(MediaState.waiting.name),
              tries: const Value(0),
              nextTryAt: Value(_now()),
            ),
          );

  /// The answers of the office. The server is right for them (SYNC.md §5).
  /// What is new for the person is given back.
  Future<List<OfficeNews>> applyMine(String body) => _db.transaction(() async {
    final items = (jsonDecode(body) as Map<String, dynamic>)['items'] as List;
    final news = <OfficeNews>[];
    for (final json in items) {
      final item = MineItem.fromJson(json as Map<String, dynamic>);
      if (EntryKind.ofWord(item.kind) == null) continue;
      if (await _apply(item) case final n?) news.add(n);
    }
    return news;
  });

  Future<OfficeNews?> _apply(MineItem item) async {
    final row = await (_db.select(
      _db.entryRows,
    )..where((e) => e.id.equals(item.id))).getSingleOrNull();
    if (row != null && row.ownerId != ownerId) return null;
    final news = newsOf(
      row == null ? null : EntryRepository.toEntry(row, const []),
      item,
    );
    final body = {
      ...row == null ? item.json : jsonDecode(row.body) as Map<String, dynamic>,
      'article': item.json['article'],
      'answer': OfficeAnswer.of(item.json),
    };
    await _db
        .into(_db.entryRows)
        .insertOnConflictUpdate(
          EntryRowsCompanion.insert(
            id: item.id,
            ownerId: ownerId,
            kind: row?.kind ?? item.kind,
            siteId: item.projectId,
            capturedAt: row?.capturedAt ?? item.capturedAt,
            state: EntryState.ofServer(item.state, item.json['step']).name,
            body: jsonEncode(body..remove('files')),
            stateLabel: Value(item.stateLabel),
            reason: Value(item.reason),
            result: Value(item.result),
            decidedBy: Value(item.decidedBy),
            decidedAt: Value(item.decidedAt),
            nextTryAt: row?.nextTryAt ?? _now(),
          ),
        );
    for (final id in item.files) {
      await _fileAtServer(id, item.id);
    }
    return news;
  }

  /// Something that the office may still answer: worth asking again while the
  /// app is closed. Older than three days, it is no more a matter of minutes.
  Future<bool> waitsForOffice() async {
    final since = _now().subtract(const Duration(days: 3));
    final row =
        await (_db.select(_db.entryRows)
              ..where(
                (e) =>
                    e.ownerId.equals(ownerId) &
                    e.state.equals(EntryState.sent.name) &
                    e.kind.equals(EntryKind.team.word).not() &
                    e.capturedAt.isBiggerThanValue(since),
              )
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  /// What is still on this phone, for « État du téléphone » (T408). Older than
  /// a week, a refusal is known.
  Future<StillHere> stillHere() async {
    final week = _now().subtract(const Duration(days: 7));
    final entries =
        await (_db.select(_db.entryRows)..where(
              (e) =>
                  e.ownerId.equals(ownerId) &
                  e.state.isIn([
                    EntryState.saved.name,
                    EntryState.stopped.name,
                  ]),
            ))
            .get();
    final files = [
      for (final r
          in await (_db.select(_db.mediaRows).join([
                innerJoin(
                  _db.entryRows,
                  _db.entryRows.id.equalsExp(_db.mediaRows.entryId),
                  useColumns: false,
                ),
              ])..where(
                _db.entryRows.ownerId.equals(ownerId) &
                    _db.entryRows.state.equals(EntryState.stopped.name).not() &
                    _db.mediaRows.state.equals(MediaState.received.name).not(),
              ))
              .get())
        r.readTable(_db.mediaRows),
    ];
    final saved = entries.where((e) => e.state == EntryState.saved.name);
    final waiting = files.where((m) => m.state == MediaState.waiting.name);
    final hours = [
      for (final e in saved) e.capturedAt,
      for (final m in waiting) m.createdAt,
    ]..sort();
    return (
      entries: saved.length,
      files: waiting.length,
      since: hours.firstOrNull,
      stopped:
          entries
              .where(
                (e) =>
                    e.state == EntryState.stopped.name &&
                    e.capturedAt.isAfter(week),
              )
              .length +
          files
              .where(
                (m) =>
                    m.state == MediaState.stuck.name &&
                    m.createdAt.isAfter(week),
              )
              .length,
    );
  }

  /// The voices of the office of the last days, to hear without internet: a
  /// refusal, a question, an answer.
  Future<List<String>> officeVoices() async {
    final rows =
        await (_db.select(_db.entryRows)..where(
              (e) =>
                  e.ownerId.equals(ownerId) &
                  (e.state.equals(EntryState.refused.name) |
                      e.kind.isIn([
                        EntryKind.message.word,
                        EntryKind.shared.word,
                      ])) &
                  (e.decidedAt.isNull() |
                      e.decidedAt.isBiggerThanValue(
                        _now().subtract(
                          const Duration(days: Cleaning.photoDays),
                        ),
                      )),
            ))
            .get();
    final voices = <String>[];
    for (final row in rows) {
      final answer = EntryRepository.toEntry(row, const []).answer;
      if (answer.hasVoice) voices.add(row.id);
      voices.addAll(answer.message?.voices ?? const []);
    }
    return voices;
  }

  Future<void> _fileAtServer(String id, String entryId) => _db
      .into(_db.mediaRows)
      .insert(
        MediaRowsCompanion.insert(
          id: id,
          entryId: entryId,
          kind: MediaKind.photo.name,
          path: '',
          sha256: '',
          state: MediaState.received.name,
          nextTryAt: _now(),
          createdAt: _now(),
        ),
        onConflict: DoUpdate(
          (_) => MediaRowsCompanion(state: Value(MediaState.received.name)),
        ),
      );
}

/// stopped: refused by the server in the last 7 days, they never leave alone.
typedef StillHere = ({int entries, int files, DateTime? since, int stopped});

OutgoingFile toOutgoing(MediaRow row) => OutgoingFile(
  id: row.id,
  entryId: row.entryId,
  kind: row.kind.toUpperCase(),
  sha256: row.sha256,
  path: row.path,
);
